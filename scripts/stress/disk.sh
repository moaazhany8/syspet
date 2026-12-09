#!/usr/bin/env bash
# Experiment 2 - disk. fallocate -l ${GB}G big.tmp, hold HOLD seconds (default 60), delete it.
# A big disk barely changes with 1 GB: that is the point of the diary - choose YOUR hungry threshold from it.
# shellcheck source=scripts/stress/_lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
GB="${GB:-1}"; HOLD="${HOLD:-60}"; DIR="${STRESS_DIR:-$HOME}"; FILE="$DIR/syspet-big.tmp"
cleanup() { rm -f "$FILE"; }
trap 'cleanup; exit 130' INT TERM
trap cleanup EXIT

avail_kb=$(df -Pk "$DIR" | awk 'NR == 2 { print $4 }')
if (( avail_kb < (GB + 2) * 1024 * 1024 )); then echo "Refusing: less than $((GB + 2)) GB free in $DIR (we always keep 2 GB spare)."; exit 1; fi
dev_here=$(df -P "$DIR" | awk 'NR == 2 { print $1 }'); dev_watched=$(df -P "$DISK_MOUNT" | awk 'NR == 2 { print $1 }')
[[ $dev_here == "$dev_watched" ]] || echo "WARNING: $DIR is on $dev_here but the pet watches $dev_watched ($DISK_MOUNT). Set STRESS_DIR to a folder on the watched disk."

stress_begin disk
step "df -h $DIR | tail -n 1  ->  $(df -h "$DIR" | tail -n 1)"
step "fallocate -l ${GB}G $FILE"; fallocate -l "${GB}G" "$FILE" || exit 1
step "holding the file for ${HOLD}s"; sleep "$HOLD"
step "rm $FILE"; cleanup
stress_end "fallocate -l ${GB}G, hold ${HOLD}s, delete"
