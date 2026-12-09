#!/usr/bin/env bash
# Purpose: prove the collector is correct by comparing its numbers with top, free and df.
# Tolerances: CPU +-15 points (two different 1-2 second samples), memory +-2, disk +-2.5 (df rounds).
set -u
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"; load_config
export LC_ALL=C
echo "Reading our collector (2 s) ..."
eval "$(bash "$ROOT/collector/collect.sh" --once | tr ' ' '\n' | sed 's/^/ours_/' | tr '\n' ' ')"
top_cpu=$(top -bn2 -d1 | grep '^%Cpu' | tail -n 1 | sed -E 's/.*[ ,]([0-9.]+) id.*/\1/' | awk '{ printf "%.1f", 100 - $1 }')
free_mem=$(free -k | awk '/^Mem:/ { printf "%.1f", ($2 - $7) * 100 / $2 }')
df_free=$(df -P "$DISK_MOUNT" | awk 'NR == 2 { sub("%", "", $5); print 100 - $5 }')
fail=0
check() {   # check NAME OURS THEIRS TOLERANCE TOOL
  local ok; ok=$(awk -v a="$2" -v b="$3" -v t="$4" 'BEGIN { d = a - b; if (d < 0) d = -d; print (d <= t) ? "PASS" : "FAIL" }')
  printf '%-14s ours=%-7s %-5s=%-7s tolerance=%-4s %s\n' "$1" "$2" "$5" "$3" "$4" "$ok"
  [[ $ok == PASS ]] || fail=1
}
# The collector output is intentionally eval'd above to import its named values.
# shellcheck disable=SC2154
check cpu_pct       "$ours_cpu_pct"       "$top_cpu"  15  top
# shellcheck disable=SC2154
check mem_pct       "$ours_mem_pct"       "$free_mem" 2   free
# shellcheck disable=SC2154
check disk_free_pct "$ours_disk_free_pct" "$df_free"  2.5 df
exit $fail
