# Bug stories — Moaaz's final student version

These three stories are the final student-facing versions, based on Moaaz's recorded project notes and screenshots. AI assistance is disclosed in `AI_LOG.md`; the events, measurements, screenshots, and fixes were checked against the project records. The screenshots under `evidence/screenshots/` are historical and show the older “Delta Dabbler” title.

## Bug 1: The pet became scared during normal CPU stress

During an earlier CPU experiment, I saw the guard report `apt-extracttemp`, `mandb`, `ps`, and `head` as unknown busy processes while the visible CPU use was about 12%. The pet became scared even though I was running a normal stress experiment. The source screenshot is the historical `evidence/screenshots/bug1.png`.

At first I thought the guard had found a suspicious process. When I investigated, I found that the earlier check used `ps -eo pcpu`. That value is averaged over the lifetime of a process, so short-lived commands could look busy. Some of the commands were also part of the guard's own pipeline.

I kept the known safe commands in `config/allowed-processes.txt`. In the current implementation, the guard also samples `/proc/PID/stat` twice and calculates a CPU delta for tracked PIDs. This makes the check closer to “busy now” instead of trusting a lifetime average. The check uses `/proc` delta sampling when its inputs are readable. If the required `/proc` inputs cannot be read, it falls back to the supplied `ps` CPU value; the test fixtures also exercise this fallback.

**Evidence status:** This screenshot records the historical symptom. In the discussion, I will explain the original event and the current fix, and identify the image as historical.

## Bug 2: Switching between local and Docker caused false guard alerts

When I switched between local mode and Docker mode, I saw the guard raise a scared alert for the web port `8080` and report a changed or removed watched-file path under `/host/etc/`. The historical source is `evidence/screenshots/bug2.png`.

At first I thought a new listener or a watched file had appeared unexpectedly. The real problem was that local mode and Docker mode see different paths and namespaces. A shared baseline could compare a local path such as `/etc/passwd` with the Docker view `/host/etc/passwd`, or treat a Docker-only listener as a new host listener.

I fixed this by separating the baselines: local mode uses `data/guard/local`, while the Docker guard uses `/data/guard/docker`. Each mode can accept its own baseline with `scripts/syspet.sh accept local` or `scripts/syspet.sh accept`.

Docker is optional for this handoff. I keep this story because it records a real design problem from the project notes. The screenshot is historical and is labelled as such.

## Bug 3: Old local loops kept running and produced duplicate or stale state

I also had a problem where an old collector, brain, or guard loop continued running after a local launch. A second launch could then run beside it and write to the same data files. This produced repeated or contradictory readings. The historical troubleshooting screenshots are `evidence/screenshots/bug3.png` and `evidence/screenshots/bug3-fixed.png`.

At first I thought the current services were producing the repeated readings. The actual cause was that a previous local launch had left background processes alive. The new launch did not have exclusive ownership of the data files.

I fixed the local launcher so it records the three service PIDs and stops still-matching tracked processes before starting a new set. I also added `scripts/syspet.sh stop-local` for explicit recovery, and the PID checks verify the command before sending a signal.

**Evidence status:** These images document the historical troubleshooting session. In the discussion, I will explain the Ctrl-C and `stop-local` recovery behavior in my own words.

## Short discussion version

- **Bug 1:** The old process CPU check trusted lifetime-average `ps pcpu`, so short-lived guard commands looked suspicious. The current fix uses an allowlist plus `/proc` delta sampling.
- **Bug 2:** Local and Docker modes used different views of paths and ports but shared a baseline. The fix separates local and Docker baselines. Docker is optional in this handoff.
- **Bug 3:** Old local service loops survived a restart and wrote stale or duplicate state. The fix tracks PIDs, stops matching processes, and provides `stop-local` recovery.
