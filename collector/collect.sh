#!/usr/bin/env bash
# Purpose: SENSES - every INTERVAL seconds: read metrics, resolve the mood, append one line to
#          history.csv, publish status.json (atomic) and write a line to alerts.log on a mood change.
# Inputs:  config/syspet.conf, /proc, /sys, df, ss, prediction.json (brain), guard-events.log (guard dog)
# Outputs: $HISTORY_FILE, $STATUS_FILE, $ALERTS_FILE
# Usage:   collect.sh            run forever (Ctrl-C or SIGTERM stops it cleanly)
#          collect.sh --once     print one reading to the screen and exit (used by verify-metrics.sh)
# Owner:   senses
set -u -o pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
load_config
source "$ROOT/collector/metrics.sh"
source "$ROOT/collector/mood.sh"
# LOG_TAG is consumed by log() in lib/common.sh.
# shellcheck disable=SC2034
LOG_TAG=collector
HEADER='timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood'

# json_num VALUE: a number stays a number, NA becomes null
json_num() { if [[ $1 == NA || -z $1 ]]; then echo null; else echo "$1"; fi; }

# guard_state: GUARD_ALERT=1 when the guard dog logged something in the last GUARD_WINDOW seconds
guard_state() {
  GUARD_ALERT=0; GUARD_LAST=""
  [[ -s $GUARD_EVENTS_FILE ]] || return 0
  local line
  line=$(awk -F'|' -v t=$(( $(now) - GUARD_WINDOW )) '$1 >= t { last = $0 } END { print last }' "$GUARD_EVENTS_FILE")
  if [[ -n $line ]]; then GUARD_ALERT=1; GUARD_LAST=${line#*|}; GUARD_LAST=${GUARD_LAST/|/: }; fi
}

# prediction_state: PRED_WORRIED=1 when the brain says trouble is coming (and the file is fresh)
prediction_state() {
  PRED_WORRIED=0; PRED_REASON=""
  [[ -s $PREDICTION_FILE ]] || return 0
  local ts
  ts=$(grep -o '"timestamp":[0-9]*' "$PREDICTION_FILE" | head -n 1 | cut -d: -f2)
  [[ -n $ts ]] && (( $(now) - ts <= PREDICTION_MAX_AGE )) || return 0
  if grep -q '"worried":true' "$PREDICTION_FILE"; then
    PRED_WORRIED=1
    PRED_REASON=$(grep -o '"reason":"[^"]*"' "$PREDICTION_FILE" | head -n 1 | cut -d'"' -f4)
  fi
}

# rate A B SECONDS -> KB per second between two byte counters (never negative)
rate() { awk -v a="$1" -v b="$2" -v s="$3" 'BEGIN { d = a - b; if (d < 0 || s <= 0) d = 0; printf "%.1f\n", d / 1024 / s }'; }

write_status() {
  printf '{"timestamp":%s,"interval":%s,"cpu_pct":%s,"mem_pct":%s,"disk_free_pct":%s,"load1":%s,"temp_c":%s,"zombies":%s,"listen_ports":%s,"rx_kbps":%s,"tx_kbps":%s,"mood":"%s","reason":"%s"}\n' \
    "$ts" "$INTERVAL" "$(json_num "$CPU_PCT")" "$(json_num "$MEM_PCT")" "$(json_num "$DISK_FREE")" "$(json_num "$LOAD1")" \
    "$(json_num "$TEMP_C")" "$(json_num "$ZOMBIES")" "$(json_num "$PORTS")" "$rx_k" "$tx_k" "$MOOD" "$(json_escape "$REASON")" | atomic_write "$STATUS_FILE"
}

# one_cycle: sample everything, resolve the mood, publish. Needs prev_* and prev_ts from the caller.
one_cycle() {
  local total idle rx tx
  ts=$(now)
  read -r total idle < <(cpu_counters); read -r rx tx < <(net_counters)
  CPU_PCT=$(cpu_pct "$total" "$idle" "$prev_total" "$prev_idle")
  rx_k=$(rate "$rx" "$prev_rx" $(( ts - prev_ts ))); tx_k=$(rate "$tx" "$prev_tx" $(( ts - prev_ts )))
  MEM_PCT=$(mem_used_pct); DISK_FREE=$(disk_free_pct); LOAD1=$(load1)
  TEMP_C=$(temp_c); ZOMBIES=$(zombies); PORTS=$(listen_ports)
  for v in CPU_PCT MEM_PCT DISK_FREE LOAD1 ZOMBIES; do [[ -n ${!v} ]] || printf -v "$v" NA; done   # never leave a field empty
  prev_total=$total; prev_idle=$idle; prev_rx=$rx; prev_tx=$tx; prev_ts=$ts
}

if [[ ${1:-} == --once ]]; then
  read -r prev_total prev_idle < <(cpu_counters); read -r prev_rx prev_tx < <(net_counters); prev_ts=$(now)
  sleep 2; one_cycle
  echo "cpu_pct=$CPU_PCT mem_pct=$MEM_PCT disk_free_pct=$DISK_FREE load1=$LOAD1 temp_c=$TEMP_C zombies=$ZOMBIES listen_ports=$PORTS"
  exit 0
fi

mkdir -p "$DATA_DIR"
[[ -s $HISTORY_FILE ]] || echo "$HEADER" > "$HISTORY_FILE"
# SIGTERM (docker stop) and Ctrl-C end the loop between two samples, never in the middle of a write.
trap 'log "stopping"; exit 0' TERM INT
mood_init; prev_mood=""; cycles=0
read -r prev_total prev_idle < <(cpu_counters); read -r prev_rx prev_tx < <(net_counters); prev_ts=$(now)
log "started, interval ${INTERVAL}s, history ${HISTORY_FILE}"
sleep 1 & wait $!    # first CPU reading needs a short gap, later ones use INTERVAL

while :; do
  load_config                       # live edits of syspet.conf apply from here on
  one_cycle; guard_state; prediction_state
  mood_step
  echo "$ts,$CPU_PCT,$MEM_PCT,$DISK_FREE,$LOAD1,$TEMP_C,$ZOMBIES,$PORTS,$rx_k,$tx_k,$MOOD" >> "$HISTORY_FILE"
  write_status
  if [[ $MOOD != "$prev_mood" ]]; then   # every mood change is an alert: time|old|new|reason
    echo "$ts|${prev_mood:--}|$MOOD|$REASON" >> "$ALERTS_FILE"
    log "mood ${prev_mood:--} -> $MOOD ($REASON)"; prev_mood=$MOOD
  fi
  cycles=$((cycles + 1))
  if (( cycles % 100 == 0 )); then rotate_file "$HISTORY_FILE" "$HISTORY_MAX_LINES" 1; rotate_file "$ALERTS_FILE" "$ALERTS_MAX_LINES" 0; fi
  sleep "$INTERVAL" & wait $!       # "& wait" lets SIGTERM interrupt the sleep at once
done
