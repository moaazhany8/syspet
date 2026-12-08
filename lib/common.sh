#!/usr/bin/env bash
# Purpose: helpers shared by every SysPet script (config loading, atomic writes, log rotation).
# Usage:   source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"; load_config
# Owner:   shared (all four parts)

ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
SYSPET_CONF="${SYSPET_CONF:-$ROOT/config/syspet.conf}"

# load_config: (re)read syspet.conf. A knob that came from the environment is kept as-is;
# every other knob is unset first, so a live edit of the file really takes effect.
load_config() {
  local k
  for k in $(grep -oE '^[A-Z][A-Z0-9_]*=' "$SYSPET_CONF" | tr -d '='); do
    printenv "$k" > /dev/null || unset "$k"
  done
  # shellcheck source=/dev/null
  source "$SYSPET_CONF"
}

now() { date +%s; }

# atomic_write FILE: content comes from stdin. Write a temp file, then rename it, so the
# web page never reads a half-written file (rename is atomic on the same filesystem).
atomic_write() {
  local f="$1" tmp="$1.tmp.$$"
  cat > "$tmp" && mv -f "$tmp" "$f"
}

# json_escape TEXT: make TEXT safe inside a JSON string.
json_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

# rotate_file FILE MAX_LINES KEEP_HEADER: when FILE is longer than MAX_LINES keep only the
# newest half (and the first line when KEEP_HEADER=1). Used for history.csv and alerts.log.
rotate_file() {
  local f="$1" max="$2" header="$3" n
  [[ -f "$f" ]] || return 0
  n=$(wc -l < "$f")
  (( n > max )) || return 0
  {
    (( header == 1 )) && head -n 1 "$f"
    tail -n $(( max / 2 )) "$f"
  } > "$f.tmp.$$" && mv -f "$f.tmp.$$" "$f"
}

log() { printf '%s [%s] %s\n' "$(date +%T)" "${LOG_TAG:-syspet}" "$*" >&2; }
