#!/usr/bin/env bash
# Purpose: decide the pet's mood from one row of metrics. Library: source it.
#   mood_init            once at start
#   mood_step            once per sample, after setting the INPUT variables
# Inputs:  CPU_PCT MEM_PCT DISK_FREE LOAD1 TEMP_C ZOMBIES GUARD_ALERT PRED_WORRIED  (+ thresholds in syspet.conf)
# Outputs: MOOD REASON
# How it avoids flicker: (1) every mood has an ENTER and a lower LEAVE threshold (hysteresis);
#   (2) a new mood must win DWELL samples in a row before it is shown (scared is shown at once).
# Owner:   senses

declare -A M_SENT M_PRIO          # filled from config/moods.conf
declare -A ACTIVE WHY             # per mood: is its condition on now? and why

# Float comparisons through awk. "NA" (no sensor) never matches.
ge() { [[ $1 != NA && $2 != NA ]] && awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 >= b + 0) }'; }
gt() { [[ $1 != NA && $2 != NA ]] && awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 >  b + 0) }'; }
le() { [[ $1 != NA && $2 != NA ]] && awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 <= b + 0) }'; }
lt() { [[ $1 != NA && $2 != NA ]] && awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 <  b + 0) }'; }

mood_init() {
  SHOWN=""; CAND=""; CAND_N=0; SLEEP_STREAK=0
  ACTIVE=(); WHY=()
}

load_moods() {
  local name face sent prio
  # face is part of the file format; the mood resolver only needs the sentence and priority here.
  # shellcheck disable=SC2034
  while IFS='|' read -r name face sent prio; do
    [[ -z $name || $name == \#* ]] && continue
    M_SENT[$name]=$sent; M_PRIO[$name]=$prio
  done < "$ROOT/config/moods.conf"
}

# latch MOOD ENTER STAY: hysteresis. If the mood is already on, it stays on while STAY=1;
# if it is off, it turns on only when ENTER=1.
latch() {
  if [[ ${ACTIVE[$1]:-0} == 1 ]]; then ACTIVE[$1]=$3; else ACTIVE[$1]=$2; fi
}

mood_step() {
  load_moods
  local enter stay m raw best=999 need

  # tired: CPU, load average or memory too high
  enter=0; { ge "$CPU_PCT" "$CPU_TIRED" || ge "$LOAD1" "$LOAD_TIRED" || ge "$MEM_PCT" "$MEM_TIRED"; } && enter=1
  stay=0;  { gt "$CPU_PCT" "$CPU_TIRED_LEAVE" || gt "$LOAD1" "$LOAD_TIRED_LEAVE" || gt "$MEM_PCT" "$MEM_TIRED_LEAVE"; } && stay=1
  latch tired "$enter" "$stay"
  WHY[tired]="CPU ${CPU_PCT}% / load ${LOAD1} / memory ${MEM_PCT}% (limits ${CPU_TIRED}% / ${LOAD_TIRED} / ${MEM_TIRED}%)"

  # hungry: free disk space too low
  enter=0; le "$DISK_FREE" "$DISK_HUNGRY" && enter=1
  stay=0;  lt "$DISK_FREE" "$DISK_HUNGRY_LEAVE" && stay=1
  latch hungry "$enter" "$stay"
  WHY[hungry]="Only ${DISK_FREE}% of the disk is free (limit ${DISK_HUNGRY}%)"

  # feverish: temperature high, or (extra metric) too many zombie processes
  enter=0; { ge "$TEMP_C" "$TEMP_FEVER" || ge "$ZOMBIES" "$ZOMBIE_FEVER"; } && enter=1
  stay=0;  { ge "$TEMP_C" "$TEMP_FEVER_LEAVE" || gt "$ZOMBIES" "$ZOMBIE_FEVER_LEAVE"; } && stay=1
  latch feverish "$enter" "$stay"
  WHY[feverish]="Temperature ${TEMP_C} C, zombie processes ${ZOMBIES} (limits ${TEMP_FEVER} C / ${ZOMBIE_FEVER})"

  # scared / worried: decided by the guard dog and the brain
  ACTIVE[scared]=$GUARD_ALERT;  WHY[scared]="Guard dog: ${GUARD_LAST:-security event}"
  ACTIVE[worried]=$PRED_WORRIED; WHY[worried]="Brain: ${PRED_REASON:-trouble predicted}"

  # sleeping: CPU and load low for SLEEP_SECONDS in a row
  if lt "$CPU_PCT" "$SLEEP_CPU" && lt "$LOAD1" "$SLEEP_LOAD"; then SLEEP_STREAK=$((SLEEP_STREAK + 1)); else SLEEP_STREAK=0; fi
  need=$(( (SLEEP_SECONDS + INTERVAL - 1) / INTERVAL ))
  ACTIVE[sleeping]=0; (( SLEEP_STREAK >= need )) && ACTIVE[sleeping]=1
  WHY[sleeping]="Quiet for ${SLEEP_STREAK} samples in a row"

  # raw mood = the active mood with the smallest priority number; happy when nothing is active
  raw=happy
  for m in "${!M_PRIO[@]}"; do
    if [[ ${ACTIVE[$m]:-0} == 1 ]] && (( M_PRIO[$m] < best )); then best=${M_PRIO[$m]}; raw=$m; fi
  done

  # dwell: show a new mood only after it won DWELL samples in a row (first sample and scared: at once)
  if [[ -z $SHOWN || $raw == scared ]]; then SHOWN=$raw; CAND=""; CAND_N=0
  elif [[ $raw == "$SHOWN" ]]; then CAND=""; CAND_N=0
  else
    if [[ $raw == "$CAND" ]]; then CAND_N=$((CAND_N + 1)); else CAND=$raw; CAND_N=1; fi
    if (( CAND_N >= DWELL )); then SHOWN=$raw; CAND=""; CAND_N=0; fi
  fi
  MOOD=$SHOWN
  REASON=${WHY[$MOOD]:-${M_SENT[$MOOD]:-ok}}
  # REASON is read by the collector after this sourced function returns.
  # shellcheck disable=SC2034
  [[ $MOOD == happy ]] && REASON="Everything is below the warning levels"
}
