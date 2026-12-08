#!/usr/bin/env bash
# Demo trigger for the GUARD DOG: opens a harmless listener on 127.0.0.1:4444 for 60 s.
# The guard sees a NEW listening port within GUARD_INTERVAL seconds and the pet gets scared.
port="${PORT:-4444}"; secs="${SECS:-60}"
echo "Listening on 127.0.0.1:$port for ${secs}s (Ctrl-C to stop earlier) ..."
timeout "$secs" python3 -m http.server "$port" --bind 127.0.0.1 > /dev/null 2>&1
echo "closed."
