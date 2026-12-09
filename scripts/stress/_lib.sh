#!/usr/bin/env bash
# Purpose: shared by cpu.sh / disk.sh / mem.sh. Prints every step with a time, and at the end writes
#          evidence/stress-diary/<MEMBER>/<experiment>.md with the commands, the times, the matching
#          history.csv lines and the mood changes. YOU still add the screenshot (see the file).
# Usage:   MEMBER=yourname scripts/stress/cpu.sh      (the collector must be running)
set -u
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"; load_config
MEMBER="${MEMBER:-${USER:-member}}"
OUT_DIR="$ROOT/evidence/stress-diary/$MEMBER"
RECOVER="${RECOVER:-30}"          # seconds to keep recording after the stress ends (the pet recovers)
CMDS=()

step() { local line; line="$(date '+%F %T')  $*"; echo "$line"; CMDS+=("$line"); }

stress_begin() {
  EXP=$1; START=$(now); mkdir -p "$OUT_DIR"
  [[ -s $HISTORY_FILE ]] || echo "WARNING: $HISTORY_FILE is empty - start the collector first (scripts/syspet.sh local  or  up)."
  step "START experiment '$EXP' as $(whoami)@$(hostname)"
}

stress_end() {   # $1 = what to describe in the report
  local end out
  step "recording the recovery for ${RECOVER}s"; sleep "$RECOVER"
  end=$(now); out="$OUT_DIR/$EXP.md"
  {
    echo "# Stress experiment: $EXP"
    echo
    echo "- Machine: $(whoami)@$(hostname)   ($(uname -sr))"
    echo "- Start: $(date -d "@$START" '+%F %T')  (epoch $START)   End: $(date -d "@$end" '+%F %T')  (epoch $end)"
    echo "- What it does: $1"
    echo "- Thresholds in effect: CPU_TIRED=$CPU_TIRED MEM_TIRED=$MEM_TIRED DISK_HUNGRY=$DISK_HUNGRY (free %)"
    echo
    echo "## Commands and times"
    echo '```'; printf '%s\n' "${CMDS[@]}"; echo '```'
    echo
    echo "## Matching lines of history.csv"
    echo '```'
    awk -F, -v a=$((START - INTERVAL)) -v b=$((end + INTERVAL)) 'NR == 1 || ($1 >= a && $1 <= b)' "$HISTORY_FILE" 2> /dev/null
    echo '```'
    echo
    echo "## Mood changes (alerts.log: epoch|old|new|reason)"
    echo '```'
    awk -F'|' -v a="$START" -v b="$end" '$1 >= a && $1 <= b' "$ALERTS_FILE" 2> /dev/null
    echo '```'
    echo
    echo "## Screenshot  (TODO - you must add it yourself)"
    echo "Take it WHILE the pet changes mood. The terminal prompt with your username and hostname must be visible."
    echo
    echo "![pet during $EXP, $(whoami)@$(hostname)](screenshots/$EXP.png)"
    echo
    echo "## What I noticed (write 2-3 sentences in your own words)"
    echo
    echo "TODO"
  } > "$out"
  echo "Evidence written to $out"
  echo "Next: save your screenshot to $OUT_DIR/screenshots/$EXP.png and fill in the last section."
}
