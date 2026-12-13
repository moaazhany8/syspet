# Bug stories — drafts for Moaaz to confirm in his own words

The course asks for three real bugs explained in the team's own words. This file keeps the technical facts and the evidence status separate. The descriptions below are not a substitute for Moaaz's personal explanation. Before submission, confirm each event, rewrite the explanation in his own words, and attach a matching final-page screenshot. The existing `evidence/screenshots/bug*.png` files are historical screenshots with the older “Delta Dabbler” page title; do not relabel them as current Jathoum evidence.

## Bug 1: The pet became scared during normal CPU stress — historical draft

- **Historical observation:** During an earlier CPU experiment, the guard reported `apt-extracttemp`, `mandb`, `ps`, and `head` as unknown busy processes while the visible CPU use was about 12%. The source screenshot is `screenshots/bug1.png`.
- **Initial interpretation:** The event looked like a suspicious process, but the commands were short-lived system or guard-pipeline commands.
- **Historical cause:** The earlier implementation used `ps -eo pcpu`. Its lifetime-average percentage could make short-lived commands look busy, and the guard's own pipeline could appear in the scan.
- **Current fix:** The allowlist remains in `config/allowed-processes.txt`, and the current implementation samples `/proc/PID/stat` twice to calculate a CPU delta for tracked PIDs. The fixture fallback is used only when `/proc` is unavailable in tests.
- **Evidence status:** The old screenshot documents the historical symptom only. Moaaz must confirm the original event and explain the current fix in his own words; no current Jathoum screenshot is attached yet.

## Bug 2: Switching between local and Docker caused false guard alerts — optional historical draft

- **Historical observation:** `screenshots/bug2.png` shows a scared alert for port `8080` and a changed or removed watched-file path under `/host/etc/` after Docker services started.
- **Initial interpretation:** A new listener or watched file appeared unexpectedly.
- **Cause recorded in the project notes:** Local and Docker modes see different resource paths and namespaces. A shared baseline could compare `/etc/passwd` with `/host/etc/passwd`, or a Docker-only listener, as if it were an unexpected change.
- **Recorded fix:** Local mode uses `data/guard/local`; Docker guard uses `/data/guard/docker`. Each baseline is accepted in the mode where it will be used: `scripts/syspet.sh accept local` or `scripts/syspet.sh accept`.
- **Evidence status:** Docker is optional for this handoff. Count this as a final bug story only if Moaaz confirms that the event happened and wants to discuss the optional Compose mode. Otherwise, replace it with another real bug he personally observed and can document without inventing evidence.

## Bug 3: Old local loops kept running and produced duplicate or stale state — historical draft

- **Historical observation:** The project notes describe old collector, brain, or guard loops surviving a local run. `screenshots/bug3.png` and `screenshots/bug3-fixed.png` show the older troubleshooting session.
- **Initial interpretation:** The current services appeared to be producing repeated or contradictory readings.
- **Cause recorded in the project notes:** A previous local launch had left background services alive, so another launch could run alongside them and write to the same data files.
- **Recorded fix:** `scripts/syspet.sh local` records the three service PIDs and stops still-matching tracked processes before starting a new local set. `scripts/syspet.sh stop-local` stops a tracked set explicitly, and PID checks verify the command before signalling it.
- **Evidence status:** Confirm the Ctrl-C shutdown and `stop-local` recovery path on the project machine, then write the account in Moaaz's own words and attach final Jathoum before/after screenshots. The existing screenshots remain historical.

## Final confirmation fields

For each story, fill these fields only after the student has checked the real event:

```text
Confirmed by: Moaaz
Date of confirmation:
What I personally observed:
What I first thought:
What caused it:
What I changed:
How I verified the fix:
Final screenshot paths:
```
