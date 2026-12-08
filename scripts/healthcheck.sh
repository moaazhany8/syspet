#!/usr/bin/env bash
# Healthy = FILE exists and was modified less than MAX_AGE seconds ago.  Usage: healthcheck.sh FILE MAX_AGE
f=$1; max=$2
[[ -f $f ]] && (( $(date +%s) - $(stat -c %Y "$f") <= max ))
