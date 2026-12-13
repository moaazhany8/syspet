#!/usr/bin/env bash
# Purpose: GUARD DOG check 3 - failed logins. Count failure lines of the last LOGIN_WINDOW seconds
#          (a sliding window, like fail2ban); LOGIN_FAILS or more = event.
# Library: sourced by guard.sh. Sources: every readable file in $AUTH_LOGS, else journalctl.
# Owner:   guard dog

# epoch_of_line LINE: unix time of the timestamp at the start of a syslog line ("Dec  7 10:00:01 ...")
# or an ISO-8601 line ("2026-12-07T10:00:01+02:00 ..."). Prints nothing when it cannot parse.
epoch_of_line() {
  local line="$1" ts
  if [[ $line =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T ]]; then ts=${line%% *}; else ts=${line:0:15}; fi
  date -d "$ts" +%s 2> /dev/null
}

# login_line_hash FILE LINE: hash one line so copy-truncated/replaced logs can be recognized.
login_line_hash() {
  local file="$1" number="$2"
  (( number > 0 )) || { printf '%s' '-'; return 0; }
  sed -n "${number}p" "$file" | sha256sum | awk '{print $1}'
}

# count_recent_failures FILE: count post-baseline failures still inside the rolling window.
# Keep the initial offset fixed so events split across polls are counted together. A replacement,
# truncation, or changed baseline marker resets the cursor to the start of the current file.
count_recent_failures() {
  local file="$1" line t n=0 limit=$(( $(now) - LOGIN_WINDOW ))
  local lines offset offset_file identity stored_identity="" first_hash="" anchor_hash=""
  local current_first current_anchor
  mkdir -p "${LOGIN_OFFSET_DIR:-$BASELINE_DIR}"
  offset_file="${LOGIN_OFFSET_DIR:-$BASELINE_DIR}/login-$(printf '%s' "$file" |
    cksum | awk '{print $1}').offset"
  lines=$(wc -l < "$file" | tr -d ' ')
  identity=$(stat -c '%d:%i' -- "$file" 2> /dev/null || printf 'unknown')
  offset=""
  if [[ -f $offset_file ]]; then
    read -r stored_identity offset first_hash anchor_hash < "$offset_file" || true
  fi

  # On first run, learn existing history so startup does not alert on old failures.
  if [[ -z $stored_identity || ! $offset =~ ^[0-9]+$ || -z $first_hash || -z $anchor_hash ]]; then
    offset=$lines
    stored_identity=$identity
    first_hash=$(login_line_hash "$file" 1)
    anchor_hash=$(login_line_hash "$file" "$offset")
    printf '%s %s %s %s\n' "$stored_identity" "$offset" "$first_hash" "$anchor_hash" > "$offset_file"
    printf '0\n'
    return 0
  fi

  current_first=$(login_line_hash "$file" 1)
  current_anchor=$(login_line_hash "$file" "$offset")
  if [[ $identity != "$stored_identity" || $first_hash != "$current_first" || $anchor_hash != "$current_anchor" ]] || (( lines < offset )); then
    # A replacement/rotation may contain recent events even when its line count is unchanged.
    offset=0
    stored_identity=$identity
    first_hash=$current_first
    anchor_hash='-'
  fi
  printf '%s %s %s %s\n' "$stored_identity" "$offset" "$first_hash" "$anchor_hash" > "$offset_file"

  if (( lines > offset )); then
    while IFS= read -r line; do
      t=$(epoch_of_line "$line")
      [[ -n $t ]] && (( t >= limit )) && n=$((n + 1))
    done < <(sed -n "$((offset + 1)),${lines}p" "$file" 2> /dev/null |
      grep -Ei 'failed password|authentication failure|invalid user')
  fi
  echo "$n"
}

check_logins() {
  local f total=0 found=0
  for f in $AUTH_LOGS; do
    [[ -r $f ]] || continue
    found=1; total=$(( total + $(count_recent_failures "$f") ))
  done
  if (( found == 0 )) && command -v journalctl > /dev/null 2>&1; then   # fallback for systemd-only systems
    found=1
    total=$(journalctl --no-pager -q --since "${LOGIN_WINDOW} seconds ago" 2> /dev/null | grep -Eic 'failed password|authentication failure|invalid user')
  fi
  (( found == 1 )) || return 0                                         # no log source on this machine
  (( total >= LOGIN_FAILS )) && emit logins "at least ${LOGIN_FAILS} failed logins in the last ${LOGIN_WINDOW}s"
  return 0
}
