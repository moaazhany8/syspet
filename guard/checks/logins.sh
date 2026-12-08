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

# count_recent_failures FILE: failure lines inside the window (only the last 500 lines are read)
count_recent_failures() {
  local line t n=0 limit=$(( $(now) - LOGIN_WINDOW ))
  while IFS= read -r line; do
    t=$(epoch_of_line "$line")
    [[ -n $t ]] && (( t >= limit )) && n=$((n + 1))
  done < <(tail -n 500 "$1" 2> /dev/null | grep -Ei 'failed password|authentication failure|invalid user')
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
