#!/usr/bin/env bash
# Purpose: one command for everything.   scripts/syspet.sh help
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; export ROOT
cd "$ROOT" || exit 1
SYSPET_UID=$(id -u)
SYSPET_GID=$(id -g)
export SYSPET_UID SYSPET_GID                         # containers write ./data as you

local_pids_file="${DATA_DIR:-$ROOT/data}/run/local.pids"
local_process_matches() {
  local pid="$1" args cwd
  [[ $pid =~ ^[0-9]+$ ]] || return 1
  args=$(ps -p "$pid" -o args= 2>/dev/null) || return 1
  if [[ $args == *"$ROOT/collector/collect.sh"* || $args == *"$ROOT/brain/brain.sh"* || $args == *"$ROOT/guard/guard.sh"* ]]; then
    return 0
  fi
  # Also recognize loops left by the older launcher, which used relative script paths.
  cwd=$(readlink -f "/proc/$pid/cwd" 2>/dev/null) || return 1
  [[ $cwd == "$ROOT" && ( $args == *collector/collect.sh* || $args == *brain/brain.sh* || $args == *guard/guard.sh* ) ]]
}
local_process_ids() {
  local pid entry
  if [[ -f $local_pids_file ]]; then
    while IFS= read -r pid; do
      local_process_matches "$pid" && echo "$pid"
    done < "$local_pids_file"
  else
    # Recover loops left by the older launcher, which did not write a PID file.
    for entry in /proc/[0-9]*; do
      pid=${entry##*/}
      local_process_matches "$pid" && echo "$pid"
    done
  fi
}
stop_local() {
  local pid remaining=0
  local -a pids=()
  mapfile -t pids < <(local_process_ids)
  if ((${#pids[@]} == 0)); then
    rm -f "$local_pids_file"
    echo "No local SysPet processes found."
    return 0
  fi
  for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
  for _ in 1 2 3 4 5; do
    remaining=0
    mapfile -t pids < <(local_process_ids)
    ((${#pids[@]} == 0)) || remaining=1
    (( remaining == 0 )) && break
    sleep 1
  done
  if (( remaining == 0 )); then
    rm -f "$local_pids_file"
    echo "Tracked local SysPet processes stopped."
  else
    echo "Some tracked processes did not stop; inspect $local_pids_file." >&2
    return 1
  fi
}

case ${1:-help} in
  up)     docker compose up --build -d && echo "Open http://localhost:8080/   (logs: scripts/syspet.sh logs)" ;;
  down)   docker compose down ;;
  logs)   docker compose logs -f --tail=50 ;;
  ps)     docker compose ps ;;
  local)  # no Docker: stop leftovers, then start one tracked set of local services
          RUN="${DATA_DIR:-$ROOT/data}/run"; mkdir -p "$RUN"
          stop_local || exit 1
          export BASELINE_DIR="${BASELINE_DIR:-${DATA_DIR:-$ROOT/data}/guard/local}"
          bash "$ROOT/collector/collect.sh" 2> "$RUN/collector.log" & p1=$!
          bash "$ROOT/brain/brain.sh"       2> "$RUN/brain.log" & p2=$!
          bash "$ROOT/guard/guard.sh"       2> "$RUN/guard.log" & p3=$!
          printf '%s\n' "$p1" "$p2" "$p3" > "$local_pids_file"
          trap 'kill "$p1" "$p2" "$p3" 2>/dev/null || true; wait; rm -f "$local_pids_file"; echo stopped' EXIT INT TERM
          bash "$ROOT/scripts/serve.sh" ;;
  stop-local) stop_local ;;
  accept) if [[ ${2:-} == local ]]; then BASELINE_DIR="${BASELINE_DIR:-${DATA_DIR:-$ROOT/data}/guard/local}" bash "$ROOT/guard/guard.sh" --accept; else docker compose run --rm --no-deps guard bash /app/guard/guard.sh --accept; fi ;;
  test)   bash tests/run.sh ;;
  verify) bash scripts/verify-metrics.sh ;;
  stress) shift; bash "scripts/stress/${1:?cpu|disk|mem}.sh" ;;
  trigger) shift; bash "scripts/trigger-${1:?port|file|process|login|zombie}.sh" "${@:2}" ;;
  status) cat data/status.json; echo; cat data/prediction.json; echo ;;
  *)      cat <<'USAGE'
scripts/syspet.sh COMMAND
  up | down | logs | ps      Docker: start, stop, follow logs, list services
  local                      start local services after stopping tracked leftovers
  stop-local                 stop the tracked local collector, brain, and guard
  accept [local]             approve current ports and file hashes as normal
  test                       unit tests (no Docker needed)
  verify                     compare our metrics with top / free / df
  stress cpu|disk|mem        stress experiments for the evidence pack (set MEMBER=yourname)
  trigger port|file|process|login|zombie   safe demo triggers for the discussion
  status                     print status.json and prediction.json
USAGE
          ;;
esac
