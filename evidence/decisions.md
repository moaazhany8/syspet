# Decision log (options / choice / why)

This is a technical review draft based on the current code and the measurements supplied in Moaaz's stress diary. The AI-use disclosure is in `AI_LOG.md`. Before submission, Moaaz must confirm the choices and rewrite the reasons in his own words; this file must not be presented as a team discussion that did not happen.

| Component | Options | Our choice | Technical reason to confirm and rewrite personally |
|---|---|---|---|
| Log format | CSV with header / JSON lines / pipes | CSV with header, epoch first | Awk and the web page can read it by splitting columns, and the brain needs fixed metric columns. |
| Collector language | Bash + awk / Python core / another language | Bash + awk (POSIX awk for the collector) | Keeps the collector at the course's shell level and runs with the available awk implementations. Python is not a core project requirement; it remains only in optional helper scripts. |
| Mood priority | Many possible orders | scared > feverish > hungry > tired > worried > sleeping > happy | Security and hardware danger take priority; prediction matters when no immediate condition is active. |
| Anti-flicker | None / dwell only / hysteresis + dwell | Hysteresis plus dwell | Thresholds near a limit should not make the pet change mood every five seconds. |
| Prediction | Moving average / EWMA / linear trend | EWMA, SMA, and linear trend with backtesting | Backtesting compares MAE. SMA/EWMA are safer for noisy CPU data; linear is selected only when it beats the best simple model by at least 10%. |
| Extra metric | Zombies / open files / users / USB | Zombie processes can trigger feverish | WSL and VMs may have no thermal sensor, while zombie count is available from `/proc` and is safe to demonstrate. |
| Host access from Docker | Host namespaces / bind-mounted `/proc` / run on host | `pid: host` and `network_mode: host` for collector and guard in optional Compose mode | Those services need host process and socket visibility. Docker mode is optional for this handoff and is not a core course dependency here. |
| Web server | Python / nginx / nginx-unprivileged | nginx-unprivileged in Compose mode | It serves the static page without root and exposes only the required web files. Python is not required for the core web implementation. |
| Baseline storage | Read-only volume / data volume | Data volume under `data/guard` | It is simple for the class project; a real deployment would protect the baseline from a process that can write to it. |
| Guard data source for the demo | Real logs only / clearly synthetic fixture | `data/demo-auth.log` is clearly marked synthetic | WSL may not have `/var/log/auth.log`. Synthetic data is for the demo/tests only and must never be presented as a real login event. |
| Student face authorship | AI working faces / student face | Worried face `^(*.*)^?` drawn by Moaaz | Moaaz explicitly confirmed the authorship; the rendered-face screenshot is kept under `evidence/face-art/`. |

## Evidence boundary

The table records implementation decisions, not invented meeting minutes. Stress measurements and screenshots belong in `evidence/stress-diary/moaaz/`. The student should add his own short explanation beside each choice before hand-in.
