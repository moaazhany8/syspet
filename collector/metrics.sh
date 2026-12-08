#!/usr/bin/env bash
# Purpose: SENSES - one small function per metric. Library: source it, do not run it.
# Reads:   $HOST_PROC (/proc), $HOST_SYS (/sys), df, ss  (paths come from config/syspet.conf)
# Owner:   senses

# cpu_counters -> "total_ticks idle_ticks" (since boot). CPU % needs TWO readings: see cpu_pct.
# /proc/stat line: cpu user nice system idle iowait irq softirq steal ...  (fields 2..9)
cpu_counters() {
  awk '/^cpu /{ t = 0; for (i = 2; i <= 9; i++) t += $i; print t, $5 + $6 }' "$HOST_PROC/stat"
}

# cpu_pct TOTAL IDLE PREV_TOTAL PREV_IDLE -> busy % between the two readings
cpu_pct() {
  awk -v t="$1" -v i="$2" -v pt="$3" -v pi="$4" \
    'BEGIN { d = t - pt; if (d <= 0) { print 0; exit } printf "%.1f\n", (d - (i - pi)) * 100 / d }'
}

# mem_used_pct -> % of RAM in use, using MemAvailable (what programs can still get)
mem_used_pct() {
  awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{ if (t > 0) printf "%.1f\n", (t - a) * 100 / t; else print "NA" }' \
    "$HOST_PROC/meminfo"
}

# disk_free_pct -> % of the filesystem still free (df: column 3 = used, 4 = available, in KB)
disk_free_pct() {
  df -Pk "$DISK_MOUNT" 2> /dev/null | awk 'NR == 2 && ($3 + $4) > 0 { printf "%.1f\n", $4 * 100 / ($3 + $4) }'
}

load1() { cut -d' ' -f1 "$HOST_PROC/loadavg"; }

# net_counters -> "rx_bytes tx_bytes" summed over all interfaces except lo
# /proc/net/dev: after replacing the first ':' by a space, $2 = rx bytes and $10 = tx bytes.
net_counters() {
  awk 'NR > 2 { sub(":", " "); if ($1 != "lo") { rx += $2; tx += $10 } } END { printf "%.0f %.0f\n", rx, tx }' \
    "$HOST_PROC/net/dev"
}

# temp_c -> hottest thermal zone in C, or NA (WSL and most VMs have no sensors)
temp_c() {
  cat "$HOST_SYS"/class/thermal/thermal_zone*/temp 2> /dev/null |
    awk '{ v = $1; if (v > 1000) v = v / 1000; if (v > m) m = v; n++ } END { if (n) printf "%.1f\n", m; else print "NA" }'
}

# zombies -> number of zombie processes (state Z). Our EXTRA metric: it drives "feverish"
# when there is no temperature sensor. In /proc/PID/stat the state is the field after "(name) ".
zombies() {
  local n
  n=$(awk '{ sub(/^.*\) /, ""); if ($1 == "Z") n++ } END { print n + 0 }' "$HOST_PROC"/[0-9]*/stat 2> /dev/null)
  echo "${n:-0}"      # no process folders at all (a broken fixture) counts as 0, never as an empty value
}

# listen_ports -> how many listening TCP/UDP sockets (ss -tuln), or NA when ss is missing
listen_ports() {
  command -v "$SS_CMD" > /dev/null 2>&1 || { echo NA; return; }
  "$SS_CMD" -tuln 2> /dev/null | tail -n +2 | wc -l | tr -d ' '
}
