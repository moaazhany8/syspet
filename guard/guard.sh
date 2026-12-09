#!/usr/bin/env bash
# Purpose: GUARD DOG - defensive checks on THIS machine only (nothing is scanned or sent anywhere):
#          new listening ports, changed files, failed logins, unknown busy processes.
#          Every event is one line in guard-events.log; the collector turns a fresh event into "scared".
# Usage:   guard.sh            run the checks every GUARD_INTERVAL seconds, forever
#          guard.sh --once     run the checks once
#          guard.sh --accept   approve the current ports and file hashes as the new normal
# Owner:   guard dog
set -u -o pipefail
export LC_ALL=C                      # same sort order for sort and comm
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
load_config
source "$ROOT/guard/emit.sh"
source "$ROOT/guard/checks/ports.sh"
source "$ROOT/guard/checks/files.sh"
source "$ROOT/guard/checks/logins.sh"
source "$ROOT/guard/checks/procs.sh"
# LOG_TAG is consumed by log() in lib/common.sh.
# shellcheck disable=SC2034
LOG_TAG=guard
run_checks() { check_ports; check_files; check_logins; check_procs; }

mkdir -p "$DATA_DIR" "$BASELINE_DIR"
case ${1:-} in
  --accept) accept_ports; accept_files; echo "Baselines accepted. New ports and file changes are now normal."; exit 0 ;;
  --once)   run_checks; exit 0 ;;
esac

trap 'log "stopping"; exit 0' TERM INT
log "started, checking every ${GUARD_INTERVAL}s, baseline in ${BASELINE_DIR}"
while :; do
  load_config
  run_checks
  touch "$DATA_DIR/guard.alive"       # heartbeat for the Docker healthcheck
  sleep "$GUARD_INTERVAL" & wait $!
done
