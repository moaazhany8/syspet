#!/usr/bin/env bash
# Purpose: GUARD DOG check 1 - a listening port that is not in the approved baseline is suspicious.
# Library: sourced by guard.sh. Baseline file: $BASELINE_DIR/ports.txt ("tcp 0.0.0.0:22" per line).
# Owner:   guard dog

# current_ports: "netid local-address:port" for every listening socket, sorted and unique
current_ports() {
  command -v "$SS_CMD" > /dev/null 2>&1 || return 1
  "$SS_CMD" -tuln 2> /dev/null | awk 'NR > 1 { print $1, $5 }' | sort -u
}

accept_ports() {            # approve what is listening right now
  local cur
  cur=$(current_ports) || { log "ports: ss not found, skipping"; return 0; }
  mkdir -p "$BASELINE_DIR"; printf '%s\n' "$cur" > "$BASELINE_DIR/ports.txt"
  log "ports baseline saved ($(printf '%s\n' "$cur" | wc -l | tr -d ' ') sockets)"
}

check_ports() {
  local base="$BASELINE_DIR/ports.txt" cur line
  cur=$(current_ports) || return 0
  [[ -f $base ]] || { accept_ports; return 0; }          # first run: learn what is normal
  # comm -13 = lines that exist only in the second input = ports that are new
  while IFS= read -r line; do
    [[ -n $line ]] && emit ports "new listening port: $line"
  done < <(comm -13 "$base" <(printf '%s\n' "$cur"))
}
