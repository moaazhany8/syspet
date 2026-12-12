# SysPet design choices

These choices reflect the code and the measurements currently recorded for Moaaz's machine. Review them against the stress diaries and make sure the student can explain each decision in their own words.

## A. Log format

`data/history.csv` is comma-separated with a header and one row every `INTERVAL` seconds (default 5). Epoch time is first:

```text
timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood
```

`NA` means the machine has no reading, such as no temperature sensor. Awk and JavaScript can split a row on commas; epoch-first timestamps make time windows straightforward.

## B. Thresholds

Each mood has an enter and leave threshold to reduce flicker.

| Mood | Enters when | Leaves when | Evidence / reason |
|---|---|---|---|
| tired | CPU >= 70%, load >= 3.0, or memory >= 85% | CPU <= 60%, load <= 2.0, and memory <= 75% | Moaaz recorded idle CPU around 3-11%, memory around 8%, CPU stress near 99.8%, and memory stress at 86.7%. |
| hungry | free disk <= 10% | free disk > 15% | A 1 GB test file changed the recorded 1007 GB disk from 99.5% to 99.4% free. |
| feverish | temperature >= 80 C or zombies >= 5 | temperature < 70 C and zombies <= 2 | The recorded WSL machine has no temperature sensor; the zombie count is the extra demo metric. |
| sleeping | CPU < 5% and load < 0.30 for 180 seconds | any activity | This is the current implementation setting. Compare it with the actual idle measurements before final submission. |
| scared | a guard event in the last 60 seconds | 60 seconds without events | A security event takes priority and is immediate. |
| worried | the brain forecasts a limit crossing within 30 minutes | forecast returns below the limit | Uses the forecast and its reported reason. |

A new mood must win two samples (`DWELL=2`); scared is immediate. Priority: scared > feverish > hungry > tired > worried > sleeping > happy.

## C. Personality

Jathoum is a night creature from Arab folklore with two horns that sits on your chest while you sleep. It speaks in short first-person sentences. When tired, it gets a headache and says its head is splitting. The working faces in `config/moods.conf` are ASCII; at least one face still needs the student's own drawing and an author entry in `README.md`. The live page shows the current ASCII face plus an illustrated SVG Jathoum: pale periwinkle body, golden horns, one face and one accent colour per mood, and a small gallery of all seven faces.

## D. Extra metric

Zombie processes, counted from `/proc/PID/stat`, are the extra metric used when a virtual machine has no thermal sensor. The pet becomes feverish at five zombies and returns below three.

## E. Report style

`web/report.html` summarizes the most recent hour: min/average/max per metric, minutes per mood, a CPU/memory SVG chart, a disk SVG chart, and print-friendly styling.

## Known limits (good to know for the demo)
- The guard samples `/proc/PID/stat` twice and calculates a CPU delta for tracked PIDs. A process that exits between samples can still disappear before it is classified, and the fixture fallback is only for test environments.
- `yes`, `stress` and `stress-ng` are in `config/allowed-processes.txt` on purpose, so that our CPU stress test makes the pet Tired and not Scared.
