#!/usr/bin/env bash
# Demo trigger for our EXTRA METRIC: makes N zombie processes (default 8) for SECS (default 90) so the
# pet gets feverish even without a temperature sensor.
# How: `sleep 1 &` children exit after 1 s; the shell then becomes `sleep SECS` by `exec`, which never
# calls wait(), so the dead children stay as zombies until it ends.
n="${N:-8}"; secs="${SECS:-90}"
echo "Creating $n zombies for ${secs}s ..."
bash -c "for i in \$(seq $n); do sleep 1 & done; exec sleep $secs"
