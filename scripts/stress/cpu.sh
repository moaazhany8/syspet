#!/usr/bin/env bash
# Experiment 1 - CPU. Starts one `yes > /dev/null` per core (a single one barely moves a multi-core CPU),
# runs DURATION seconds (default 120), then kills them. Cleanup also happens on Ctrl-C.
# shellcheck source=scripts/stress/_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
DURATION="${DURATION:-120}"; WORKERS="${WORKERS:-$(nproc)}"; pids=()
cleanup() { for p in "${pids[@]:-}"; do [[ -n $p ]] && kill "$p" 2> /dev/null && wait "$p" 2> /dev/null; done; pids=(); }
trap 'cleanup; exit 130' INT TERM
trap cleanup EXIT

stress_begin cpu
for _ in $(seq "$WORKERS"); do yes > /dev/null & pids+=($!); step "yes > /dev/null &      (pid $!)"; done
step "waiting ${DURATION}s while the pet should get tired"; sleep "$DURATION"
cleanup; step "kill ${WORKERS} yes process(es): done"
stress_end "$WORKERS x 'yes > /dev/null' for ${DURATION}s"
