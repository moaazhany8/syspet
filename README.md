# SysPet - your computer has feelings

SysPet turns computer health into a small creature on a web page. It samples system metrics, records history, predicts near-future problems, raises alerts, and runs defensive checks. The creature in this project is Jathoum, a night creature from Arab folklore with two horns and a headache when tired.

The live page is a small night scene: Jathoum is drawn as an animated two-horned SVG creature, the ASCII face from `config/moods.conf` stays visible next to it, and a gallery shows all seven faces. Below the creature are nine live gauges, the brain's 30-minute forecast, the last five alerts, and a link to the last-hour report.

```text
collector -> data/history.csv, status.json, alerts.log -> live web page and report
brain     -> data/prediction.json (30 minutes ahead)    -> worried mood
guard dog -> data/guard-events.log                      -> scared mood
```

## Team and owners

This project records Moaaz as the owner of all four parts.

| Part | Owner recorded in this copy | Branch |
|---|---|---|
| Senses (collector) | Moaaz | `senses` |
| Face and skeleton (web, compose, README) | Moaaz | `face` |
| Brain (prediction) | Moaaz | `brain` |
| Guard dog | Moaaz | `guard-dog` |

The course asks each member to draw at least one of the seven faces and asks the README to say who drew which face. The current face set began as AI-assisted suggestions. The Worried face is recorded as Moaaz's student-drawn face below. The one-person project only needs the owner to draw at least one face, and the remaining working faces are not claimed as student-drawn.

| Mood | Working face (`config/moods.conf`) | Drawn by |
|---|---|---|
| happy | `^(^v^)^` | AI-assisted working face; not claimed as student-drawn |
| tired | `^(-_-)^#` | AI-assisted working face; not claimed as student-drawn |
| hungry | `^(o~o)^?` | AI-assisted working face; not claimed as student-drawn |
| feverish | `^(>_<)^~` | AI-assisted working face; not claimed as student-drawn |
| scared | `^(O_O)^!` | AI-assisted working face; not claimed as student-drawn |
| worried | `^(*.*)^?` | Moaaz |
| sleeping | `^(-v-)^zZ` | AI-assisted working face; not claimed as student-drawn |

## Run it

Needs Linux, WSL Ubuntu/Kali, or a VM; Bash, awk, and standard Linux tools.
Python is not used by the collector, brain, guard, or web code; it is only an optional
helper for the local server, demo tour, memory stress, and port trigger scripts.
Docker mode is optional for this handoff and needs Docker Engine or Docker Desktop with Compose v2.

```bash
# Local mode: collector, brain, guard, and web page (Ctrl-C stops the services)
scripts/syspet.sh local

# Stop a previous local run if it was left behind
scripts/syspet.sh stop-local

# Docker mode
scripts/syspet.sh up
scripts/syspet.sh logs
scripts/syspet.sh down

# Checks and discussion tools
scripts/syspet.sh test
bash tests/e2e-local.sh
bash tests/e2e-docker.sh       # requires Docker
scripts/syspet.sh verify
scripts/syspet.sh stress cpu   # use MEMBER=yourname
scripts/demo-moods.sh          # show all seven moods, 15s each (collector stopped)
scripts/syspet.sh trigger port
scripts/syspet.sh accept       # Docker guard baseline
scripts/syspet.sh accept local # local guard baseline
```

Open `http://localhost:8080/`. If editing shell files on Windows, preserve LF line endings as requested by `.gitattributes` and `.editorconfig`.

## Project map

```text
config/syspet.conf   sampling interval, thresholds, paths, and guard settings
config/moods.conf    mood|ASCII face|sentence|priority
lib/common.sh        shared config, atomic writes, and log rotation
collector/           metrics, mood selection, history, status, and alerts
brain/               three prediction models and backtesting
guard/               port, file, login, and process checks
web/                 live page (animated SVG creature + ASCII faces), styles, and last-hour report
docker-compose.yml   collector, brain, guard, and web services
scripts/             launcher, verification, stress, and demo triggers
tests/               unit tests, end-to-end scripts, and synthetic fixtures
evidence/            team-produced stress records, screenshots, decisions, and bug stories
docs/GIT_PLAN.md     branch, ownership, and pull-request checklist
```

## Minimum version

| # | Course requirement | Implementation |
|---|---|---|
| 1 | Collector logs every N seconds | `collector/collect.sh` writes `data/history.csv` using `INTERVAL` |
| 2 | Live face, metrics, and last five alerts | `web/index.html`, `web/style.css`, and `web/app.js` (creature + ASCII face, nine gauges, alert list, faces gallery) |
| 3 | Alert on threshold crossing | Mood changes are written to `data/alerts.log` and shown in the page |
| 4 | Prediction with a reason | `brain/brain.sh --once` writes `data/prediction.json` |
| 5 | At least two defensive checks | Four checks: ports, file hashes, failed logins, and unknown busy processes |
| 6 | Optional Compose mode | `docker-compose.yml`; not required for the local Bash/web review |
| 7 | Last-hour HTML report | `web/report.html` and `web/report.js` |

## Evidence still needed for the course hand-in

- The brief calls for three stress experiments per member. For Moaaz, this branch contains CPU, disk, and memory notes plus current Jathoum screenshots under `evidence/stress-diary/moaaz/screenshots/`. The notes identify matching history rows, and the screenshots show the terminal username and hostname. Moaaz confirms this is a one-person project.
- The images in `evidence/screenshots/bug*.png` are historical Delta Dabbler captures. Keep them unchanged and labelled as historical; do not use them as current Jathoum stress screenshots. The current Jathoum stress captures are stored separately in the stress diary.
- `evidence/bug-stories.md` contains three final formatted stories based on real project records. Manus assistance for two stories is recorded in `AI_LOG.md`; Moaaz must explain the details in his own words.
- Review `evidence/decisions.md` and `DESIGN.md` before the discussion. The thresholds reflect the recorded Moaaz measurements, and he must be able to explain the reasons.
- Moaaz confirms that the TA approved Jathoum. Keep the registration/sketch proof if the course asks for an attachment.
- Commit counts, CI status and test counts change every day: see `git log`, the GitHub Actions page and the output of `scripts/syspet.sh test` for the real numbers. Docker is optional for this handoff.

## Seven mood rules

Thresholds are configurable in `config/syspet.conf` and documented in `DESIGN.md`. The pet uses hysteresis and a two-sample dwell to avoid rapid mood changes; a guard event changes it to scared immediately. The page shows the current face plus a gallery of all seven faces, and each mood also changes the creature's face, accent colour and animation.

## Project status

The code and evidence pack are prepared for submission. The handoff keeps real Git history, measurements, screenshots, and student authorship. The remaining preparation is rehearsal: run the local demo, practise one small live change, and explain the four parts and the evidence.
