# Bug stories - team drafts for the student to confirm and rewrite

The brief asks for three real bugs explained in the team's own words. These drafts summarize the project notes and screenshots already in this folder. Confirm every detail against the original run and rewrite the explanations personally before submission. The existing screenshots show an older page title (“Delta Dabbler”); retake them with the final Jathoum page before counting them as final evidence.

## Bug 1: The pet became scared during normal CPU stress (historical draft)

- **Observed:** During the CPU experiment, the guard reported `apt-extracttemp`, `mandb`, `ps`, and `head` as unknown busy processes while CPU use was about 12%. Screenshot: `screenshots/bug1.png`.
- **What we first thought:** The guard had found a suspicious process.
- **Cause recorded in the historical project notes:** The earlier check used `ps -eo pcpu`, whose lifetime average can look high for short-lived commands. Some commands were also part of the guard's own pipeline.
- **Fix recorded in the historical notes:** Add known short-lived system commands to `config/allowed-processes.txt`. The current implementation additionally samples `/proc/PID/stat` twice and calculates a CPU delta for tracked PIDs.
- **Student check:** Confirm the original event, the allowlist change, and the current delta-sampling behavior on the project machine. Do not present the old screenshot as proof of the current implementation.

## Bug 2: Switching between local and Docker caused false guard alerts

- **Observed:** `screenshots/bug2.png` shows a scared alert for the web port `8080` and a changed/removed watched-file path under `/host/etc/` after the Docker services started.
- **What we first thought:** A new listener or watched file had appeared unexpectedly.
- **Cause:** Local mode and Docker mode see different addresses for the same machine resources. The shared baseline could therefore compare entries such as `/etc/passwd` and `/host/etc/passwd`, or a Docker-only listener, as if they were unexpected changes.
- **Fix made in this handoff:** Local mode now uses `data/guard/local`; Docker guard uses `/data/guard/docker`. Accept each baseline in the mode where it will be used: `scripts/syspet.sh accept local` or `scripts/syspet.sh accept`.
- **Student check:** Reproduce this on the project machine and capture a new screenshot with the Jathoum page.

## Bug 3: Old local loops kept running and produced duplicate or stale state

- **Observed:** The project notes describe old collector, brain, or guard loops surviving a local run. `screenshots/bug3.png` and `screenshots/bug3-fixed.png` show the troubleshooting session, including stopping leftover processes.
- **What we first thought:** The current Docker services were producing repeated or contradictory readings.
- **Cause:** A previous local launch had left background services alive, so another launch could run alongside them and write to the same data files.
- **Fix made in this handoff:** `scripts/syspet.sh local` records the three service PIDs and stops still-matching tracked processes before starting a new local set. `scripts/syspet.sh stop-local` stops a tracked set explicitly. PID checks also verify the command before signalling it.
- **Student check:** Test normal Ctrl-C shutdown and the `stop-local` recovery path. Retake before/after screenshots using the final page title.
