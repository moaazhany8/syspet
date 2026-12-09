#!/usr/bin/env bash
# Purpose: BRAIN - every BRAIN_INTERVAL seconds read the newest history rows, run brain.awk and
#          publish prediction.json (atomic). The collector turns "worried":true into the Worried mood.
# Usage:   brain.sh            run forever
#          brain.sh --once     predict once and print the JSON
#          brain.sh --backtest compare the three models on our history (see backtest.sh)
# Owner:   brain
set -u -o pipefail
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
load_config
# LOG_TAG is consumed by log() in lib/common.sh.
# shellcheck disable=SC2034
LOG_TAG=brain

# run_brain MODE: feed header + newest rows to the awk program with the knobs from syspet.conf
run_brain() {
  { head -n 1 "$HISTORY_FILE"; tail -n "$BRAIN_HISTORY_POINTS" "$HISTORY_FILE"; } 2> /dev/null |
    awk -v mode="$1" -v win="$BRAIN_WINDOW" -v horizon="$BRAIN_HORIZON_MIN" -v alpha="$BRAIN_ALPHA" -v force="$BRAIN_MODEL" \
        -v bt="$BRAIN_BACKTEST_STEPS" -v minpts="$BRAIN_MIN_POINTS" -v zlimit="$ANOMALY_Z" \
        -v cpu_thr="$CPU_TIRED" -v mem_thr="$MEM_TIRED" -v disk_thr="$DISK_HUNGRY" -v now="$(now)" \
        -f "$ROOT/brain/brain.awk"
}

case ${1:-} in
  --once)     run_brain forecast; exit 0 ;;
  --backtest) run_brain backtest; exit 0 ;;
esac

mkdir -p "$DATA_DIR"
trap 'log "stopping"; exit 0' TERM INT
log "started, predicting ${BRAIN_HORIZON_MIN} min ahead every ${BRAIN_INTERVAL}s"
while :; do
  load_config
  if [[ -s $HISTORY_FILE ]]; then run_brain forecast | atomic_write "$PREDICTION_FILE"; fi
  sleep "$BRAIN_INTERVAL" & wait $!
done
