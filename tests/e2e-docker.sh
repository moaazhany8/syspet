#!/usr/bin/env bash
# Purpose: end-to-end test WITH Docker: compose up, stress the CPU, check the pet changes mood and
#          alerts.log gets a line, then compose down. STATUS: written but NOT run by the author
#          (no Docker in the authoring sandbox) - run it once on your machine and fix what it finds.
# Needs:   Docker + compose v2, python3 not required. Takes about 4 minutes.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT" || exit 1
SYSPET_UID=$(id -u)
SYSPET_GID=$(id -g)
export SYSPET_UID SYSPET_GID
PASS=0; FAIL=0
STRESS=()
t() { if [[ "$2" == "$3" ]]; then PASS=$((PASS + 1)); echo "PASS  $1"; else FAIL=$((FAIL + 1)); echo "FAIL  $1 (expected '$2', got '$3')"; fi; }
mood() { grep -o '"mood":"[a-z]*"' data/status.json 2> /dev/null | cut -d'"' -f4; }
cleanup() {
  docker compose down > /dev/null 2>&1
  if ((${#STRESS[@]})); then kill "${STRESS[@]}" 2> /dev/null || true; fi
}
trap cleanup EXIT

docker compose config -q; t "compose file is valid" "0" "$?"
rm -f data/*.json data/*.log data/*.csv; rm -rf data/guard
docker compose up --build -d; t "compose up" "0" "$?"
for _ in $(seq 1 60); do [[ -s data/status.json ]] && break; sleep 2; done
t "collector writes status.json" "1" "$([[ -s data/status.json ]] && echo 1 || echo 0)"
t "web answers on :8080" "200" "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/)"
t "web serves status.json" "200" "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/data/status.json)"
t "web serves moods.conf" "200" "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/config/moods.conf)"
t "web hides syspet.conf" "404" "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/config/syspet.conf)"

echo "stressing every core for 90 s ..."
for _ in $(seq "$(nproc)"); do yes > /dev/null & STRESS+=("$!"); done
for _ in $(seq 1 60); do [[ $(mood) == tired ]] && break; sleep 2; done
t "the pet becomes tired" "tired" "$(mood)"
t "alerts.log has a tired line" "1" "$([[ $(grep -c '|tired|' data/alerts.log) -ge 1 ]] && echo 1 || echo 0)"
kill "${STRESS[@]}" 2> /dev/null || true
sleep 5; docker compose ps --format '{{.Service}} {{.Health}}' | sed 's/^/health: /'
echo; echo "$PASS passed, $FAIL failed"; (( FAIL == 0 ))
