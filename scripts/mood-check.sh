#!/usr/bin/env bash
# Purpose: "what would the pet feel if the numbers were like this?" Handy to check a threshold change.
# Usage:   scripts/mood-check.sh CPU_PCT=85 DISK_FREE=40     (unset values are calm defaults)
set -u
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"; load_config
source "$ROOT/collector/mood.sh"
CPU_PCT=10; MEM_PCT=30; DISK_FREE=60; LOAD1=1.0; TEMP_C=NA; ZOMBIES=0; GUARD_ALERT=0; PRED_WORRIED=0
for kv in "$@"; do declare "${kv%%=*}=${kv#*=}"; done
mood_init
for _ in $(seq 1 $(( (SLEEP_SECONDS + INTERVAL - 1) / INTERVAL + DWELL + 1 ))); do mood_step; done
echo "$MOOD  -  $REASON"
