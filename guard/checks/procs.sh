#!/usr/bin/env bash
# Purpose: GUARD DOG check 4 - an unknown process that keeps the CPU busy (miner, runaway script).
#          "Unknown" = its name is not in config/allowed-processes.txt. It must be seen
#          UNKNOWN_CPU_SAMPLES checks in a row, so a short spike does not scare the pet.
# Note:    ps shows the CPU % averaged over the whole life of the process, which is fine here.
# Library: sourced by guard.sh. Owner: guard dog

declare -A PROC_STREAK

check_procs() {
  local pid pcpu comm seen=" "
  command -v "$PS_CMD" > /dev/null 2>&1 || return 0
  while read -r pid pcpu comm; do
    awk -v c="$pcpu" -v t="$UNKNOWN_CPU_PCT" 'BEGIN { exit !(c + 0 >= t + 0) }' || continue
    grep -v '^#' "$ALLOWED_PROCESSES_FILE" 2> /dev/null | grep -qxF -- "$comm" && continue
    seen+="$comm "
    PROC_STREAK[$comm]=$(( ${PROC_STREAK[$comm]:-0} + 1 ))
    (( PROC_STREAK[$comm] >= UNKNOWN_CPU_SAMPLES )) && emit procs "unknown process $comm (pid $pid) keeps the CPU busy"
  done < <("$PS_CMD" -eo pid=,pcpu=,comm= --sort=-pcpu 2> /dev/null | head -n 5)
  for comm in "${!PROC_STREAK[@]}"; do                                 # forget processes that calmed down
    [[ $seen == *" $comm "* ]] || unset "PROC_STREAK[$comm]"
  done
  return 0
}
