# DESIGN.md - our five design choices (A-E)

Values below are defaults written by the AI assistant (DEFAULT-TO-TUNE). Replace them with what YOUR stress diary
shows and keep Git history of the changes.

## A. Log format
`data/history.csv`, comma separated, header line, one row per `INTERVAL` seconds (default 5), epoch time first:
`timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood`
`NA` means "this machine has no such value" (no sensor, no ss). Why: awk and JavaScript split it with one call;
epoch first makes time windows (last hour, last 30 minutes) a simple comparison.

## B. Thresholds (each has an ENTER and a lower LEAVE value, so the pet does not flap)
| Mood | Enters when | Leaves when | Where it came from |
|---|---|---|---|
| tired | CPU >= 70 or load >= 3.0 or memory >= 85 | CPU <= 60 and load <= 2.0 and memory <= 75 | TODO: from our diary ("our CPU idles at __%") |
| hungry | free disk <= 10 % | free disk > 15 % | TODO |
| feverish | temperature >= 80 C or zombies >= 5 | temperature < 70 C and zombies <= 2 | TODO |
| sleeping | CPU < 5 and load < 0.30 for 180 s | any activity | TODO |
| scared | a guard event in the last 60 s | 60 s without events | design |
| worried | brain forecast crosses a limit within 30 min | forecast back below | design |
Anti-flicker: a new mood must win `DWELL` (2) samples in a row; scared is immediate.
Priority: scared > feverish > hungry > tired > worried > sleeping > happy (`config/moods.conf`).

## C. Personality
Name: **Delta Dabbler** (DEFAULT-TO-TUNE; register yours with the TA). A small river bird that dabbles at the edge of
the Nile and takes the machine's health personally. Way of talking: short, first person, a little dramatic.
One habit: it shakes when scared and floats little "z"s when asleep. Faces are in `config/moods.conf` (each member
must redraw at least one and write who drew which in README.md).

## D. Extra metric
**Zombie processes** (processes that finished but whose parent never collected them), counted from `/proc/PID/stat`.
Mood: feverish when >= 5 (leaves at <= 2). Why: WSL and VMs have no thermal sensor, and zombies can be created safely
and on purpose for the live demo (`scripts/syspet.sh trigger zombie`).

## E. Report style
`web/report.html`: last hour measured from the newest sample, a min/avg/max table per metric, minutes spent in each
mood, an SVG line chart for CPU and memory and one for free disk, print-friendly CSS.
