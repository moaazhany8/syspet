#!/usr/bin/env bash
# Purpose: one command for everything.   scripts/syspet.sh help
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; export ROOT
cd "$ROOT" || exit 1
export SYSPET_UID=$(id -u) SYSPET_GID=$(id -g)       # containers write ./data as you

case ${1:-help} in
  up)     docker compose up --build -d && echo "Open http://localhost:8080/   (logs: scripts/syspet.sh logs)" ;;
  down)   docker compose down ;;
  logs)   docker compose logs -f --tail=50 ;;
  ps)     docker compose ps ;;
  local)  # no Docker: the three loops in the background + the web page in the foreground
          RUN="${DATA_DIR:-$ROOT/data}/run"; mkdir -p "$RUN"
          bash collector/collect.sh 2> "$RUN/collector.log" & p1=$!
          bash brain/brain.sh       2> "$RUN/brain.log" & p2=$!
          bash guard/guard.sh       2> "$RUN/guard.log" & p3=$!
          trap 'kill $p1 $p2 $p3 2>/dev/null; wait; echo stopped' EXIT INT TERM
          bash scripts/serve.sh ;;
  accept) if [[ ${2:-} == local ]]; then bash guard/guard.sh --accept; else docker compose run --rm --no-deps guard bash /app/guard/guard.sh --accept; fi ;;
  test)   bash tests/run.sh ;;
  verify) bash scripts/verify-metrics.sh ;;
  stress) shift; bash "scripts/stress/${1:?cpu|disk|mem}.sh" ;;
  trigger) shift; bash "scripts/trigger-${1:?port|file|process|login|zombie}.sh" "${@:2}" ;;
  status) cat data/status.json; echo; cat data/prediction.json; echo ;;
  *)      cat <<'USAGE'
scripts/syspet.sh COMMAND
  up | down | logs | ps      Docker: start, stop, follow logs, list services
  local                      no Docker: collector + brain + guard + web page (Ctrl-C stops all)
  accept [local]             approve current ports and file hashes as normal
  test                       unit tests (no Docker needed)
  verify                     compare our metrics with top / free / df
  stress cpu|disk|mem        stress experiments for the evidence pack (set MEMBER=yourname)
  trigger port|file|process|login|zombie   safe demo triggers for the discussion
  status                     print status.json and prediction.json
USAGE
          ;;
esac
