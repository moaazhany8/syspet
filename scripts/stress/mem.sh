#!/usr/bin/env bash
# Experiment 3 - memory. Allocates (and touches) enough RAM to reach TARGET_PCT used (default MEM_TIRED+3),
# holds HOLD seconds (default 60), then frees it. Refuses if less than 5% of RAM would stay available.
# shellcheck source=scripts/stress/_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
TARGET="${TARGET_PCT:-$((MEM_TIRED + 3))}"; HOLD="${HOLD:-60}"
read -r total avail < <(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{print t, a}' "$HOST_PROC/meminfo")
need_kb=$(awk -v t="$total" -v a="$avail" -v p="$TARGET" 'BEGIN { printf "%d", (p / 100) * t - (t - a) }')
(( need_kb > 0 )) || { echo "Memory is already above ${TARGET}% used. Nothing to do."; exit 0; }
(( avail - need_kb > total / 20 )) || { echo "Refusing: that would leave less than 5% of RAM available."; exit 1; }
command -v python3 > /dev/null || { echo "python3 is needed for this experiment."; exit 1; }
pid=""; cleanup() { [[ -n $pid ]] && kill "$pid" 2> /dev/null && wait "$pid" 2> /dev/null; pid=""; }
trap 'cleanup; exit 130' INT TERM
trap cleanup EXIT

stress_begin mem
step "allocating $((need_kb / 1024)) MB to reach ~${TARGET}% used (pages are touched, so the memory is really used)"
# bytearray() alone is lazy; writing one byte per 4 KB page forces the kernel to give us real memory.
python3 -c 'import sys, time
n = int(sys.argv[1]) * 1024
b = bytearray(n)
for i in range(0, n, 4096): b[i] = 1
time.sleep(int(sys.argv[2]))' "$need_kb" "$HOLD" &
pid=$!; step "python3 allocator started (pid $pid), holding ${HOLD}s"
wait "$pid" 2> /dev/null; pid=""; step "allocator finished, memory freed"
stress_end "allocate ~$((need_kb / 1024)) MB (target ${TARGET}% used), hold ${HOLD}s"
