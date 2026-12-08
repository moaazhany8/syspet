#!/usr/bin/env bash
# Demo trigger for the GUARD DOG: burns one CPU core under an unknown name (a copy of `yes` called
# syspet-demo-miner). After UNKNOWN_CPU_SAMPLES checks in a row the guard reports it. Stops after SECS (120).
secs="${SECS:-120}"; bin=""; pid=""
for d in "${TMPDIR:-/tmp}" "$HOME"; do      # /tmp may be mounted noexec, so try the home folder too
  cp "$(command -v yes)" "$d/syspet-demo-miner" 2> /dev/null && "$d/syspet-demo-miner" --version > /dev/null 2>&1 && { bin="$d/syspet-demo-miner"; break; }
done
[[ -n $bin ]] || { echo "Could not create an executable copy of yes."; exit 1; }
cleanup() { [[ -n $pid ]] && kill "$pid" 2> /dev/null; rm -f "$bin"; }
trap cleanup EXIT
trap 'exit 130' INT TERM
"$bin" > /dev/null &
pid=$!
echo "Running $bin (pid $pid) for ${secs}s: expect the pet to get scared in about 30-40 s ..."
sleep "$secs"
