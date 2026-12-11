#!/usr/bin/env bash
# Purpose: end-to-end test WITHOUT Docker. Runs the REAL collector loop on a fake /proc whose CPU load
#          we change on purpose, and checks that: the mood changes, alerts.log gets the lines,
#          history.csv / status.json have the right shape, a guard event makes the pet scared and a
#          fresh brain prediction makes it worried. Takes about 35 seconds. SYNTHETIC data only.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; export ROOT
TMP=$(mktemp -d); P="$TMP/proc"; mkdir -p "$P/net" "$TMP/data"
COL=; SIM=
cleanup() {
  if [[ -n $COL ]]; then kill "$COL" 2> /dev/null || true; fi
  if [[ -n $SIM ]]; then kill "$SIM" 2> /dev/null || true; fi
  wait "$COL" "$SIM" 2> /dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM
cp "$ROOT/tests/fixtures/proc1/meminfo" "$ROOT/tests/fixtures/proc1/loadavg" "$P/"
printf 'x\n' > "$P/net/dev"; printf 'Inter\nface\n  eth0: 100 1 0 0 0 0 0 0 100 1 0 0 0 0 0 0\n' > "$P/net/dev"
echo "0.10 0.10 0.10 1/1 1" > "$P/loadavg"; echo "idle" > "$TMP/mode"
PASS=0; FAIL=0
t() { if [[ "$2" == "$3" ]]; then PASS=$((PASS + 1)); echo "PASS  $1"; else FAIL=$((FAIL + 1)); echo "FAIL  $1 (expected '$2', got '$3')"; fi; }

# the fake CPU: every 0.4 s add 100 ticks to /proc/stat; 'busy' mode = 95 of them are user time
( busy=0; idle=0
  while :; do
    if [[ $(cat "$TMP/mode") == busy ]]; then busy=$((busy + 95)); idle=$((idle + 5)); else busy=$((busy + 2)); idle=$((idle + 98)); fi
    printf 'cpu  %d 0 0 %d 0 0 0 0 0 0\n' "$busy" "$idle" > "$P/stat.new" && mv "$P/stat.new" "$P/stat"
    sleep 0.4
  done ) & SIM=$!
sleep 1

export DATA_DIR="$TMP/data" HOST_PROC="$P" HOST_SYS=/nonexistent SS_CMD=no-such-ss
export INTERVAL=1 DWELL=2 GUARD_WINDOW=3 SLEEP_SECONDS=100000 DISK_HUNGRY=-1 DISK_HUNGRY_LEAVE=-1 ZOMBIE_FEVER=1000
bash "$ROOT/collector/collect.sh" 2> "$TMP/collector.log" & COL=$!
mood() { grep -o '"mood":"[a-z]*"' "$DATA_DIR/status.json" 2> /dev/null | cut -d'"' -f4; }
wait_for() {   # wait_for WANTED_MOOD MAX_SECONDS
  for _ in $(seq 1 "$2"); do [[ $(mood) == "$1" ]] && return 0; sleep 1; done; return 1
}

echo "phase 1: idle machine"
wait_for happy 8; t "starts happy" "happy" "$(mood)"
echo "phase 2: CPU at ~95%"; echo busy > "$TMP/mode"
wait_for tired 12; t "busy CPU -> tired within 12 s" "tired" "$(mood)"
echo "phase 3: CPU calm again"; echo idle > "$TMP/mode"
wait_for happy 12; t "calm CPU -> happy within 12 s" "happy" "$(mood)"
echo "phase 4: the guard dog logs an event"
mkdir -p "$TMP/watch" "$TMP/guard-baseline"
printf 'canary\n' > "$TMP/watch/canary.txt"
export BASELINE_DIR="$TMP/guard-baseline" WATCH_FILES="$TMP/watch/canary.txt"
export AUTH_LOGS="$TMP/no-auth-log" PS_CMD=no-such-ps
export SS_CMD="$ROOT/tests/fixtures/fake-ss.sh"
export FAKE_SS_FILE="$ROOT/tests/fixtures/ss-base.txt"
bash "$ROOT/guard/guard.sh" --once
export FAKE_SS_FILE="$ROOT/tests/fixtures/ss-new.txt"
bash "$ROOT/guard/guard.sh" --once
wait_for scared 6; t "guard event -> scared" "scared" "$(mood)"
t "scared reason mentions the guard dog" "1" "$(grep -c 'Guard dog: ports: new listening port' "$DATA_DIR/status.json")"
wait_for happy 12; t "after GUARD_WINDOW the pet calms down" "happy" "$(mood)"
echo "phase 5: the brain predicts trouble"
printf '{"timestamp":%d,"worried":true,"reason":"disk_free_pct forecast 5.0 vs limit 10 in 30 min (model linear)"}\n' "$(date +%s)" > "$DATA_DIR/prediction.json"
wait_for worried 8; t "fresh prediction -> worried" "worried" "$(mood)"

kill "$COL" 2> /dev/null; wait "$COL" 2> /dev/null; COL=
kill "$SIM" 2> /dev/null; wait "$SIM" 2> /dev/null; SIM=
t "collector logged a clean stop on SIGTERM" "1" "$(grep -c 'stopping' "$TMP/collector.log")"

echo "checking the files"
t "history.csv header" "timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood" "$(head -n 1 "$DATA_DIR/history.csv")"
t "every history row has 11 fields" "0" "$(awk -F, 'NF != 11' "$DATA_DIR/history.csv" | wc -l | tr -d ' ')"
t "history has many rows" "1" "$([[ $(wc -l < "$DATA_DIR/history.csv") -gt 10 ]] && echo 1 || echo 0)"
t "alert: happy -> tired"   "1" "$(grep -c '|happy|tired|' "$DATA_DIR/alerts.log")"
t "alert: tired -> happy"   "1" "$(grep -c '|tired|happy|' "$DATA_DIR/alerts.log")"
t "alert: happy -> scared"  "1" "$(grep -c '|happy|scared|' "$DATA_DIR/alerts.log")"
t "alert: scared -> happy"  "1" "$(grep -c '|scared|happy|' "$DATA_DIR/alerts.log")"
t "alert: happy -> worried" "1" "$(grep -c '|happy|worried|' "$DATA_DIR/alerts.log")"
if command -v python3 > /dev/null; then
  t "status.json is valid JSON" "ok" "$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["temp_c"] is None; print("ok")' "$DATA_DIR/status.json")"
fi
t "no temp file left behind" "0" "$(find "$DATA_DIR" -maxdepth 1 -name '*tmp*' -print | wc -l | tr -d ' ')"
rm -rf "$TMP"
echo; echo "$PASS passed, $FAIL failed"; (( FAIL == 0 ))
