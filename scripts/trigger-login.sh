#!/usr/bin/env bash
# Demo trigger for the GUARD DOG: appends 6 SYNTHETIC "Failed password" lines to data/demo-auth.log,
# which the guard reads like a real auth log. Nothing touches a real login. Use --clear to empty it.
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"; load_config
mkdir -p "$DATA_DIR"; f="$DATA_DIR/demo-auth.log"
if [[ ${1:-} == --clear ]]; then : > "$f"; echo "cleared"; exit 0; fi
[[ -s $f ]] || echo "# SYNTHETIC demo log written by scripts/trigger-login.sh (not a real auth log)" > "$f"
for _ in 1 2 3 4 5 6; do echo "$(date '+%b %e %H:%M:%S') demo sshd[1]: Failed password for invalid user demo from 203.0.113.9 port 2222 ssh2" >> "$f"; done
echo "6 synthetic failed logins added to $f"
