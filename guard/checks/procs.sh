#!/usr/bin/env bash
# Purpose: GUARD DOG check 4 - an unknown process that keeps the CPU busy (miner, runaway script).
#          "Unknown" = its name is not in config/allowed-processes.txt. It must be seen
#          UNKNOWN_CPU_SAMPLES checks in a row, so a short spike does not scare the pet.
# CPU is sampled from /proc between checks; the ps percentage is only a fixture fallback.
# Library: sourced by guard.sh. Owner: guard dog

declare -A PROC_STREAK
declare -A PROC_TICKS PROC_TIME

sample_cpu() {
  local pid="$1" fallback="$2" ticks stamp old_ticks old_stamp
  if [[ -r /proc/$pid/stat && -r /proc/uptime ]]; then
    read -r ticks < <(awk '{ sub(/^.*\) /, ""); print $12 + $13 }' \
      "/proc/$pid/stat")
    stamp=$(awk '{ print $1 }' /proc/uptime)
    old_ticks=${PROC_TICKS[$pid]:-}
    old_stamp=${PROC_TIME[$pid]:-}
    PROC_TICKS[$pid]="$ticks"; PROC_TIME[$pid]="$stamp"
    [[ -n $old_ticks && -n $old_stamp ]] || return 1
    awk -v d="$((ticks - old_ticks))" -v s="$stamp" -v o="$old_stamp" \
      -v hz="$(getconf CLK_TCK 2> /dev/null || echo 100)" \
      'BEGIN { if (s > o) printf "%.1f\n", d * 100 / (hz * (s - o)); }'
    return 0
  fi
  printf '%s\n' "$fallback"
}

check_procs() {
  local pid pcpu comm key seen=" "
  command -v "$PS_CMD" > /dev/null 2>&1 || return 0
  while read -r pid pcpu comm; do
    pcpu=$(sample_cpu "$pid" "$pcpu") || continue
    awk -v c="$pcpu" -v t="$UNKNOWN_CPU_PCT" 'BEGIN { exit !(c + 0 >= t + 0) }' || continue
    grep -v '^#' "$ALLOWED_PROCESSES_FILE" 2> /dev/null | grep -qxF -- "$comm" && continue
    key="$pid:$comm"; seen+="$key "
    PROC_STREAK[$key]=$(( ${PROC_STREAK[$key]:-0} + 1 ))
    (( PROC_STREAK[$key] >= UNKNOWN_CPU_SAMPLES )) &&
      emit procs "unknown process $comm (pid $pid) keeps the CPU busy"
  done < <("$PS_CMD" -eo pid=,pcpu=,comm= --sort=-pcpu 2> /dev/null | head -n 5)
  for key in "${!PROC_STREAK[@]}"; do                                  # forget calm/dead processes
    [[ $seen == *" $key "* ]] || unset "PROC_STREAK[$key]"
  done
  return 0
}
