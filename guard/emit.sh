#!/usr/bin/env bash
# Purpose: GUARD DOG - write one event line. Library: sourced by guard.sh and by the tests.
# Owner:   guard dog
declare -A LAST_EMIT

# emit CHECK MESSAGE: append "time|check|message" to guard-events.log, but not the same event
# again within GUARD_REPEAT seconds (so a port that stays open does not flood the log).
emit() {
  local key="$1|$2" t
  t=$(now)
  (( t - ${LAST_EMIT["$key"]:-0} >= GUARD_REPEAT )) || return 0
  LAST_EMIT["$key"]=$t
  echo "$t|$1|$2" >> "$GUARD_EVENTS_FILE"
  log "EVENT $1: $2"
}
