#!/usr/bin/env bash
# Purpose: show the seven moods on the live page, one every SECS seconds (default 15), so every
#          face and colour can be screenshotted. One mood can be held as long as you like, and a
#          chosen list can be played in your own order. It writes data/status.json itself, so the
#          collector must be stopped first (the collector also writes status.json).
# Usage:   scripts/syspet.sh stop-local        (in the project terminal)
#          scripts/serve.sh                    (second terminal, serves the page on :8080)
#          scripts/demo-moods.sh               (third terminal; a tour of all seven, Ctrl-C ends it)
#          SECS=10 scripts/demo-moods.sh       (faster tour)
#          MOOD=hungry scripts/demo-moods.sh   (stay on one mood until Ctrl-C)
#          MOODS="tired scared" scripts/demo-moods.sh   (only these, in this order)
# Restore: Ctrl-C puts the previous status.json back, so the collector can start cleanly again.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT" || exit 1
SECS="${SECS:-15}"
SELECTED="${MOODS:-${MOOD:-}}"
DATA="${DATA_DIR:-$ROOT/data}"
STATUS="$DATA/status.json"
BAK="$STATUS.demo-bak"

if pgrep -f "$ROOT/collector/collect.sh" > /dev/null 2>&1; then
  cat >&2 <<'MSG'
The collector is running and would overwrite status.json every few seconds.
  1) stop the stack:       scripts/syspet.sh stop-local
  2) start only the page:  scripts/serve.sh        (keep it in another terminal)
  3) run this script again here
MSG
  exit 1
fi

mkdir -p "$DATA"
[[ -f $STATUS ]] && cp "$STATUS" "$BAK"
restore() {
  if [[ -f $BAK ]]; then
    mv -f "$BAK" "$STATUS"
    echo
    echo "Previous status.json restored."
  fi
}
trap 'exit 130' INT TERM
trap restore EXIT

echo "Moods: happy tired hungry feverish worried scared sleeping"
echo

python3 - "$STATUS" "$SECS" "$SELECTED" <<'PY'
import json
import sys
import time

path = sys.argv[1]
secs = int(sys.argv[2])

# mood, face, reason, cpu, mem, disk_free, load1, temp_c, zombies, ports, rx_kbps, tx_kbps
MOODS = [
    ("happy",    "^(^v^)^", "Everything is below the warning levels",
     27.4, 54.2, 63.1, 0.62, 44.0, 0, 7, 12.4, 3.1),
    ("tired",    "^(-_-)^#", "CPU 91.4% / load 3.6 / memory 63.0% (limits 70% / 3.0 / 85%)",
     91.4, 63.0, 62.8, 3.60, 47.0, 0, 7, 48.2, 9.6),
    ("hungry",   "^(o~o)^?", "Only 4.2% of the disk is free (limit 10%)",
     32.0, 58.0, 4.2, 0.90, 46.0, 0, 7, 10.1, 2.5),
    ("feverish", "^(>_<)^~", "Temperature 92.0 C, zombie processes 0 (limits 80 C / 5)",
     61.5, 66.0, 60.0, 1.40, 92.0, 0, 7, 14.8, 4.0),
    ("worried",  "^(_._)^?", "Brain: CPU is rising quickly; expect 91% in 30 minutes",
     72.0, 70.0, 40.0, 1.90, 55.0, 0, 7, 22.0, 6.3),
    ("scared",   "^(O_O)^!", "Guard dog: ports: new listening port: tcp 127.0.0.1:4444",
     44.0, 60.0, 61.0, 1.10, 50.0, 0, 8, 18.7, 5.2),
    ("sleeping", "^(-v-)^zZ", "Quiet for 36 samples in a row",
     2.1, 52.0, 63.0, 0.08, 41.0, 0, 7, 1.2, 0.4),
]

by_name = {m[0]: m for m in MOODS}
wanted = [x for x in (sys.argv[3] if len(sys.argv) > 3 else "").replace(",", " ").split() if x]
if wanted:
    unknown = [x for x in wanted if x not in by_name]
    if unknown:
        print("Unknown mood(s): " + ", ".join(unknown), file=sys.stderr)
        print("Choose from: " + " ".join(by_name), file=sys.stderr)
        sys.exit(2)
    tour = [by_name[x] for x in wanted]
else:
    tour = MOODS

hold = len(tour) == 1
if hold:
    print(f"Holding '{tour[0][0]}' until Ctrl-C: http://localhost:8080/", flush=True)

i = 0
elapsed = 0
width = len(str(len(tour)))
while True:
    name, face, reason, cpu, mem, disk, load, temp, zomb, ports, rx, tx = tour[i % len(tour)]
    now = int(time.time())
    status = {
        "timestamp": now, "interval": 5,
        "cpu_pct": cpu, "mem_pct": mem, "disk_free_pct": disk, "load1": load,
        "temp_c": temp, "zombies": zomb, "listen_ports": ports,
        "rx_kbps": rx, "tx_kbps": tx, "mood": name, "reason": reason,
    }
    with open(path, "w") as f:
        json.dump(status, f)
    if not hold and elapsed == 0:
        n = i % len(tour) + 1
        print(f"[{time.strftime('%H:%M:%S')}] {n:{width}}/{len(tour)}  {name.upper():9} {face}"
              f"   {secs}s per mood", flush=True)
    time.sleep(5)
    elapsed += 5
    if elapsed >= secs:
        elapsed = 0
        i += 1
PY
