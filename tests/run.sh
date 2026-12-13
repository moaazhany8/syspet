#!/usr/bin/env bash
# Purpose: unit tests for every part, plain bash, no Docker. Run: tests/run.sh   (about 30 seconds)
# Data: only SYNTHETIC fixtures (tests/fixtures) and files generated here. Nothing here is evidence.
# Global mutations inside these subshells are deliberate test isolation.
# shellcheck disable=SC2030,SC2031
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; export ROOT
FX="$ROOT/tests/fixtures"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export DATA_DIR="$TMP/data"; mkdir -p "$DATA_DIR"
PASS=0; FAIL=0

t() {   # t NAME EXPECTED ACTUAL
  if [[ "$2" == "$3" ]]; then PASS=$((PASS + 1)); echo "PASS  $1"
  else FAIL=$((FAIL + 1)); echo "FAIL  $1"; echo "        expected: $2"; echo "        actual:   $3"; fi
}
section() { echo; echo "== $1"; }

# ---------------------------------------------------------------- shared library
section "lib/common.sh"
source "$ROOT/lib/common.sh"
# These single-quoted parameter expressions are written literally for load_config to evaluate.
# shellcheck disable=SC2016
printf 'ALPHA="${ALPHA:-1}"\nBETA="${BETA:-2}"\n' > "$TMP/c.conf"
# shellcheck disable=SC2016
( SYSPET_CONF="$TMP/c.conf"; load_config; a=$ALPHA; printf 'ALPHA="${ALPHA:-9}"\nBETA="${BETA:-2}"\n' > "$TMP/c.conf"; load_config
  t "live edit of the config is picked up on the next load" "1->9" "$a->$ALPHA" )
( export BETA=7; SYSPET_CONF="$TMP/c.conf"; load_config; t "an environment variable beats the config file" "7" "$BETA" )
printf 'x\n' | atomic_write "$TMP/a.txt"; t "atomic_write writes the content" "x" "$(cat "$TMP/a.txt")"
t "atomic_write leaves no temp file" "0" "$(compgen -G "$TMP/a.txt.tmp*" | wc -l | tr -d ' ')"
{ echo header; seq 1 100; } > "$TMP/r.csv"; rotate_file "$TMP/r.csv" 40 1
t "rotate_file keeps the header" "header" "$(head -n 1 "$TMP/r.csv")"
t "rotate_file keeps the newest rows" "100" "$(tail -n 1 "$TMP/r.csv")"
t "rotate_file shrinks to header + half" "21" "$(wc -l < "$TMP/r.csv" | tr -d ' ')"

# ---------------------------------------------------------------- senses: metric parsers
section "collector/metrics.sh against fixtures"
export HOST_PROC="$FX/proc1" HOST_SYS="$FX/sys" SS_CMD="$FX/fake-ss.sh" FAKE_SS_FILE="$FX/ss-base.txt"
load_config; source "$ROOT/collector/metrics.sh"
read -r tot idl < <(cpu_counters)
t "cpu_counters total and idle" "1000 800" "$tot $idl"
t "cpu_pct between two readings (50% busy)" "50.0" "$(cpu_pct 1400 1000 1000 800)"
t "cpu_pct with no time passed" "0" "$(cpu_pct 1000 800 1000 800)"
t "mem_used_pct uses MemAvailable" "75.0" "$(mem_used_pct)"
t "load1" "0.52" "$(load1)"
t "net_counters skips lo, adds all others" "3048 4596" "$(net_counters)"
t "temp_c takes the hottest zone" "62.5" "$(temp_c)"
t "temp_c is NA without sensors" "NA" "$(HOST_SYS=/nonexistent temp_c)"
t "zombies counts state Z (even with parentheses in the name)" "2" "$(zombies)"
t "zombies is 0 (not empty) when there are no process folders" "0" "$(HOST_PROC="$FX/proc2" zombies)"
t "listen_ports counts sockets" "2" "$(listen_ports)"
t "listen_ports is NA when ss is missing" "NA" "$(SS_CMD=no-such-command listen_ports)"
t "disk_free_pct is a number" "1" "$(disk_free_pct | grep -Ec '^[0-9]+(\.[0-9])?$')"

# ---------------------------------------------------------------- mood resolver
section "collector/mood.sh (mood, priority, hysteresis, dwell)"
export SLEEP_SECONDS=10 INTERVAL=5 DWELL=2
mood_seq() {   # mood_seq VAR "v1 v2 ..."  -> the shown mood after each sample (other inputs calm)
  local var=$1 vals=$2
  ( source "$ROOT/lib/common.sh"; load_config; source "$ROOT/collector/mood.sh"
    CPU_PCT=10; MEM_PCT=30; DISK_FREE=60; LOAD1=1.0; TEMP_C=NA; ZOMBIES=0; GUARD_ALERT=0; PRED_WORRIED=0
    mood_init; out=""
    for v in $vals; do printf -v "$var" '%s' "$v"; mood_step; out+="$MOOD "; done
    echo "${out% }" )
}
mood_final() {   # mood_final "VAR=value ..." -> the mood after enough samples to settle
  local assignments=$1
  ( source "$ROOT/lib/common.sh"; load_config; source "$ROOT/collector/mood.sh"
    CPU_PCT=10; MEM_PCT=30; DISK_FREE=60; LOAD1=1.0; TEMP_C=NA; ZOMBIES=0; GUARD_ALERT=0; PRED_WORRIED=0
    for kv in $assignments; do printf -v "${kv%%=*}" '%s' "${kv#*=}"; done
    mood_init; for _ in 1 2 3 4 5 6; do mood_step; done; echo "$MOOD" )
}
t "calm numbers -> happy"                 "happy"    "$(mood_final "")"
t "CPU 85% -> tired"                      "tired"    "$(mood_final "CPU_PCT=85")"
t "load average 3.5 -> tired"             "tired"    "$(mood_final "LOAD1=3.5")"
t "memory 90% -> tired"                   "tired"    "$(mood_final "MEM_PCT=90")"
t "disk 8% free -> hungry"                "hungry"   "$(mood_final "DISK_FREE=8")"
t "85 C -> feverish"                      "feverish" "$(mood_final "TEMP_C=85")"
t "no sensor + 6 zombies -> feverish"     "feverish" "$(mood_final "ZOMBIES=6")"
t "guard event -> scared"                 "scared"   "$(mood_final "GUARD_ALERT=1")"
t "brain says trouble -> worried"         "worried"  "$(mood_final "PRED_WORRIED=1")"
t "quiet machine -> sleeping"             "sleeping" "$(mood_final "CPU_PCT=2 LOAD1=0.05")"
t "priority: scared beats everything"     "scared"   "$(mood_final "GUARD_ALERT=1 ZOMBIES=9 CPU_PCT=95 DISK_FREE=2")"
t "priority: hungry beats tired"          "hungry"   "$(mood_final "DISK_FREE=5 CPU_PCT=95")"
t "priority: tired beats worried"         "tired"    "$(mood_final "CPU_PCT=95 PRED_WORRIED=1")"
t "hysteresis: 65 stays tired once tired; leaving also needs DWELL samples" "happy happy tired tired tired tired tired happy" \
  "$(DWELL=2 mood_seq CPU_PCT "65 75 75 65 62 65 55 55")"
t "flicker 69/71 does not flap"           "happy happy tired tired tired tired" "$(mood_seq CPU_PCT "69 71 69 71 69 71")"
t "dwell: a single spike is ignored"      "happy happy happy" "$(mood_seq CPU_PCT "10 90 10")"
t "scared skips the dwell"                "happy scared"      "$(mood_seq GUARD_ALERT "0 1")"
t "temperature uses its own leave value"  "happy happy feverish feverish feverish" "$(mood_seq TEMP_C "50 85 85 75 75")"
t "a changed threshold is honoured (CPU_TIRED=30)" "tired" "$(CPU_TIRED=30 CPU_TIRED_LEAVE=20 mood_final "CPU_PCT=40")"

# ---------------------------------------------------------------- brain
section "brain/brain.awk (ramp, flat, spike, learning, backtest)"
HDR='timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood'
mkhist() {   # mkhist FILE N CPU_AWK DISK_AWK   (i = 0..N-1, one point every 5 s) -> SYNTHETIC history
  { echo "$HDR"; awk -v n="$2" "BEGIN { for (i = 0; i < n; i++) printf \"%d,%s,40,%s,0.5,NA,0,3,0,0,happy\n\", 1000 + i * 5, $3, $4 }"; } > "$1"
}
brain() { HISTORY_FILE="$1" bash "$ROOT/brain/brain.sh" "${2:---once}"; }
mkhist "$TMP/ramp.csv" 400 10 "sprintf(\"%.1f\", 60 - 0.1 * i)"
out=$(brain "$TMP/ramp.csv")
t "ramp: disk trend is -1.2 %/min (known slope)" "-1.200" "$(echo "$out" | grep -o '"disk_free_pct":{[^}]*' | grep -o '"trend_per_min":[-0-9.]*' | cut -d: -f2)"
t "ramp: backtest picks the linear model"      "linear" "$(echo "$out" | grep -o '"disk_free_pct":{"model":"[a-z]*"' | cut -d'"' -f6)"
t "ramp: forecast hits the floor -> worried"   "true"   "$(echo "$out" | grep -o '"worried":[a-z]*' | cut -d: -f2)"
t "ramp: reason names the metric"              "1"      "$(echo "$out" | grep -c 'reason":"disk_free_pct forecast')"
t "BRAIN_MODEL=sma forces the model"          "sma"    "$(BRAIN_MODEL=sma brain "$TMP/ramp.csv" | grep -o '"disk_free_pct":{"model":"[a-z]*"' | cut -d'"' -f6)"
t "backtest table says linear for the ramp"    "linear" "$(brain "$TMP/ramp.csv" --backtest | awk '$1 == "disk_free_pct" { print $NF }')"
mkhist "$TMP/flat.csv" 400 12 60
t "flat history -> not worried"                "false"  "$(brain "$TMP/flat.csv" | grep -o '"worried":[a-z]*' | cut -d: -f2)"
{ echo "$HDR"; for i in $(seq 0 54); do echo "$((1000 + i * 5)),5,40,60,0.1,NA,0,3,0,0,happy"; done
  for i in $(seq 55 59); do echo "$((1000 + i * 5)),90,40,60,2,NA,0,3,0,0,tired"; done; } > "$TMP/spike.csv"
out=$(brain "$TMP/spike.csv")
t "short spike does not cause a false alarm"   "false"  "$(echo "$out" | grep -o '"worried":[a-z]*' | cut -d: -f2)"
t "short spike is flagged as unusual (z-score)" "true"  "$(echo "$out" | grep -o '"anomaly":[a-z]*' | cut -d: -f2)"
t "forecast is clamped to 0..100"              "1"      "$(brain "$TMP/ramp.csv" | grep -c '"forecast":0.0')"
mkhist "$TMP/short.csv" 5 10 60
t "too little history -> learning"             "1"      "$(brain "$TMP/short.csv" | grep -c 'Learning')"
if command -v python3 > /dev/null; then
  t "prediction.json is valid JSON" "ok" "$(brain "$TMP/ramp.csv" | python3 -c 'import json,sys; json.load(sys.stdin); print("ok")')"
fi

# ---------------------------------------------------------------- guard dog
section "guard/ (ports, files, logins, processes)"
export LC_ALL=C
guard() {   # guard "check_xxx; check_yyy"  -> runs those checks in a fresh shell (a fresh guard process)
  ( source "$ROOT/lib/common.sh"; load_config; source "$ROOT/guard/emit.sh"
    source "$ROOT/guard/checks/ports.sh"; source "$ROOT/guard/checks/files.sh"
    source "$ROOT/guard/checks/logins.sh"; source "$ROOT/guard/checks/procs.sh"
    # Checks call log indirectly; keep the unit test output focused on assertions.
    # shellcheck disable=SC2317
    log() { :; }
    mkdir -p "$BASELINE_DIR"; eval "$1" )
}
events() { [[ -f $GUARD_EVENTS_FILE ]] && wc -l < "$GUARD_EVENTS_FILE" | tr -d ' ' || echo 0; }
export BASELINE_DIR="$TMP/g/base" GUARD_EVENTS_FILE="$TMP/g/events.log" GUARD_REPEAT=300; mkdir -p "$TMP/g"
export SS_CMD="$FX/fake-ss.sh" FAKE_SS_FILE="$FX/ss-base.txt"
guard "check_ports"; t "ports: first run only learns the baseline" "0" "$(events)"
guard "check_ports"; t "ports: same ports -> no event" "0" "$(events)"
FAKE_SS_FILE="$FX/ss-new.txt" guard "check_ports"
t "ports: a new port -> one event" "1" "$(events)"
t "ports: the event names the port" "1" "$(grep -c 'tcp 0.0.0.0:4444' "$GUARD_EVENTS_FILE")"
FAKE_SS_FILE="$FX/ss-new.txt" guard "accept_ports"; : > "$GUARD_EVENTS_FILE"; FAKE_SS_FILE="$FX/ss-new.txt" guard "check_ports"
t "ports: after --accept the port is normal" "0" "$(events)"

mkdir -p "$TMP/w"; echo one > "$TMP/w/a"; echo two > "$TMP/w/b"; export WATCH_FILES="$TMP/w"; : > "$GUARD_EVENTS_FILE"
guard "check_files"; t "files: first run learns the baseline" "0" "$(events)"
echo changed >> "$TMP/w/a"; echo new > "$TMP/w/c"; rm "$TMP/w/b"; guard "check_files"
t "files: modified + added + removed -> 3 events" "3" "$(events)"
t "files: modified file is named" "1" "$(grep -c 'file modified: .*/w/a' "$GUARD_EVENTS_FILE")"
t "files: added file is named"    "1" "$(grep -c 'file added: .*/w/c' "$GUARD_EVENTS_FILE")"
t "files: removed file is named"  "1" "$(grep -c 'file removed: .*/w/b' "$GUARD_EVENTS_FILE")"

mkdir -p "$TMP/w-empty" "$TMP/g/empty"
export BASELINE_DIR="$TMP/g/empty" WATCH_FILES="$TMP/w-empty"; : > "$GUARD_EVENTS_FILE"
guard "check_files"; t "files: empty baseline learns no files" "0" "$(events)"
echo new > "$TMP/w-empty/new"; guard "check_files"
t "files: file added after empty baseline is detected" "1" "$(events)"
t "files: empty-baseline event names the file" "1" "$(grep -c 'file added: .*/w-empty/new' "$GUARD_EVENTS_FILE")"
export BASELINE_DIR="$TMP/g/base" WATCH_FILES="$TMP/w"

: > "$GUARD_EVENTS_FILE"; export AUTH_LOGS="$TMP/auth.log" LOGIN_FAILS=5 LOGIN_WINDOW=300
{ for _ in 1 2 3; do echo "$(date '+%b %e %H:%M:%S') h sshd[1]: Failed password for root from 1.2.3.4 port 22 ssh2"; done
  for _ in 4 5; do echo "$(date -Iseconds) h sshd[1]: Failed password for invalid user x from 1.2.3.4"; done; } > "$TMP/auth.log"
login_err=$(guard "check_logins" 2>&1)
t "logins: first run learns existing failures" "0" "$(events)"
t "logins: first baseline prints no arithmetic diagnostic" "" "$login_err"

export AUTH_LOGS="$TMP/auth-window.log" LOGIN_FAILS=5 LOGIN_WINDOW=60
: > "$TMP/auth-window.log"; : > "$GUARD_EVENTS_FILE"; guard "check_logins"
{ for _ in 1 2 3; do echo "$(date -Iseconds) h sshd[1]: Failed password for root"; done; } >> "$TMP/auth-window.log"
guard "check_logins"; t "logins: fewer than threshold after one poll" "0" "$(events)"
{ for _ in 1 2; do echo "$(date -d '2 minutes ago' -Iseconds) h sshd[1]: Failed password for old"; done; } >> "$TMP/auth-window.log"
guard "check_logins"; t "logins: expired failures do not count" "0" "$(events)"
{ for _ in 1 2; do echo "$(date -Iseconds) h sshd[1]: Failed password for root"; done; } >> "$TMP/auth-window.log"
guard "check_logins"; t "logins: counts recent failures across polls" "1" "$(events)"

export AUTH_LOGS="$TMP/auth-copytruncate.log" LOGIN_FAILS=5 LOGIN_WINDOW=300
{ for _ in 1 2 3 4 5; do echo "$(date -d '2 hours ago' '+%b %e %H:%M:%S') h sshd[1]: Failed password for old"; done; } > "$TMP/auth-copytruncate.log"
: > "$GUARD_EVENTS_FILE"; guard "check_logins"
{ for _ in 1 2 3 4 5; do echo "$(date -Iseconds) h sshd[1]: Failed password for root"; done; } > "$TMP/auth-copytruncate.log"
guard "check_logins"; t "logins: same-size copytruncate replacement is counted" "1" "$(events)"

export AUTH_LOGS="$TMP/auth-rotate.log"
{ for _ in 1 2 3 4 5; do echo "$(date -d '2 hours ago' '+%b %e %H:%M:%S') h sshd[1]: Failed password for old"; done; } > "$TMP/auth-rotate.log"
: > "$GUARD_EVENTS_FILE"; guard "check_logins"
{ for _ in 1 2 3 4 5; do echo "$(date -Iseconds) h sshd[1]: Failed password for root"; done; } > "$TMP/auth-rotate.new"
mv "$TMP/auth-rotate.new" "$TMP/auth-rotate.log"
guard "check_logins"; t "logins: new-inode rotation with same line count is counted" "1" "$(events)"

export AUTH_LOGS="$TMP/auth-shrink.log"
{ for _ in 1 2 3 4 5; do echo "$(date -d '2 hours ago' '+%b %e %H:%M:%S') h sshd[1]: Failed password for old"; done; } > "$TMP/auth-shrink.log"
: > "$GUARD_EVENTS_FILE"; guard "check_logins"
{ for _ in 1 2 3 4; do echo "$(date -Iseconds) h sshd[1]: Failed password for root"; done
  for _ in 1 2 3; do echo "$(date -d '2 hours ago' '+%b %e %H:%M:%S') h sshd[1]: Failed password for old"; done; } > "$TMP/auth-shrink.log"
guard "check_logins"; t "logins: truncated log counts only recent failures" "0" "$(events)"
t "logins: a missing log is not an error" "0" "$(AUTH_LOGS=/nonexistent guard "check_logins"; events)"

: > "$GUARD_EVENTS_FILE"; export PS_CMD="$FX/fake-ps.sh" FAKE_PS_FILE="$TMP/ps.txt" UNKNOWN_CPU_PCT=60 UNKNOWN_CPU_SAMPLES=3
echo " 4242 95.0 evilminer" > "$TMP/ps.txt"
guard "check_procs; check_procs"; t "procs: 2 checks in a row -> still waiting" "0" "$(events)"
guard "check_procs; check_procs; check_procs"; t "procs: 3 checks in a row -> event" "1" "$(events)"
: > "$GUARD_EVENTS_FILE"; echo " 4243 99.0 yes" > "$TMP/ps.txt"
guard "check_procs; check_procs; check_procs"; t "procs: an allowed name never alerts" "0" "$(events)"
echo " 4244 20.0 evilminer" > "$TMP/ps.txt"
guard "check_procs; check_procs; check_procs"; t "procs: below the CPU limit -> no event" "0" "$(events)"
: > "$GUARD_EVENTS_FILE"; : > "$TMP/allowed-processes.txt"
for i in 1 2 3 4 5; do printf 'trusted%s\n' "$i" >> "$TMP/allowed-processes.txt"; done
export ALLOWED_PROCESSES_FILE="$TMP/allowed-processes.txt"
{ for i in 1 2 3 4 5; do printf '90000%s 99.0 trusted%s\n' "$i" "$i"; done
  echo '900006 99.0 evilminer'; } > "$TMP/ps.txt"
guard "check_procs; check_procs; check_procs"
t "procs: detects an unknown busy process after the first five" "1" "$(events)"
: > "$GUARD_EVENTS_FILE"
guard "emit x same; emit x same; emit x other"; t "emit: the same event is logged once (GUARD_REPEAT)" "2" "$(events)"

# ---------------------------------------------------------------- collector end to end (fixtures)
section "collector loop (see tests/e2e-local.sh for the longer run)"
t "collect.sh passes bash -n"  "0" "$(bash -n "$ROOT/collector/collect.sh"; echo $?)"
t "guard.sh passes bash -n"    "0" "$(bash -n "$ROOT/guard/guard.sh"; echo $?)"
t "brain.sh passes bash -n"    "0" "$(bash -n "$ROOT/brain/brain.sh"; echo $?)"
if command -v node > /dev/null; then
  t "app.js passes a syntax check"    "0" "$(node --check "$ROOT/web/app.js"; echo $?)"
  t "report.js passes a syntax check" "0" "$(node --check "$ROOT/web/report.js"; echo $?)"
fi

echo; echo "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
