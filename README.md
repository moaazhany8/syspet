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

The course asks each member to draw at least one of the seven faces and asks the README to say who drew which face. The current face set began as AI suggestions, so replace at least one with the student's own design and record the real authorship below. See `config/moods.conf`.

| Mood | Working face (`config/moods.conf`) | Drawn by |
|---|---|---|
| happy | `^(^v^)^` | Pending student drawing and attribution |
| tired | `^(-_-)^#` | Pending student drawing and attribution |
| hungry | `^(o~o)^?` | Pending student drawing and attribution |
| feverish | `^(>_<)^~` | Pending student drawing and attribution |
| scared | `^(O_O)^!` | Pending student drawing and attribution |
| worried | `^(_._)^?` | Pending student drawing and attribution |
| sleeping | `^(-v-)^zZ` | Pending student drawing and attribution |

## Run it

Needs Linux, WSL Ubuntu/Kali, or a VM; Bash, awk, Python 3, and standard Linux tools. Docker mode also needs Docker Engine or Docker Desktop with Compose v2.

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
| 6 | Compose starts on a clean machine | `docker-compose.yml`; clean-machine behavior still needs confirmation |
| 7 | Last-hour HTML report | `web/report.html` and `web/report.js` |

## Evidence still needed for the course hand-in

- The brief calls for three stress experiments per member. This copy contains CPU, disk, and memory notes for Moaaz. Make sure the required experiment records and screenshots are included.
- The three screenshots in `evidence/screenshots/bug*.png` show an older page title, “Delta Dabbler,” rather than Jathoum. Retake evidence with the final project before treating those screenshots as final proof. Keep the original files unchanged as historical records.
- `evidence/bug-stories.md` contains three formatted drafts. Team members must confirm the details and rewrite them in their own words.
- Review `evidence/decisions.md` and `DESIGN.md` in the student's own words. The thresholds currently reflect the recorded Moaaz measurements.
- Confirm the creature name and sketch with the TA.
- The workspace copy has no `.git` directory. The connected GitHub repository has 11 branches, 10 merged pull requests, and 38 commits; all 38 currently show the same commit date, and no review submissions are recorded. The three-week history and independent-review parts still need real follow-up. These local edits have not been pushed.
- The latest GitHub Actions run failed at ShellCheck, so its unit and end-to-end jobs were skipped. The unused-variable warning in `collector/mood.sh` is fixed. On this Windows machine the unit suite now passes 69/69 and `tests/e2e-local.sh` passes 17/17 through Git Bash; Docker and GitHub Actions still need a Linux rerun. The current screenshot evidence also remains from the older page; capturing current evidence requires a working app runtime.

## Seven mood rules

Thresholds are configurable in `config/syspet.conf` and documented in `DESIGN.md`. The pet uses hysteresis and a two-sample dwell to avoid rapid mood changes; a guard event changes it to scared immediately. The page shows the current face plus a gallery of all seven faces, and each mood also changes the creature's face, accent colour and animation.

## Project status

The code and earlier evidence files are included. This handoff corrected documentation and operational issues, but it did not invent Git history, measurements, screenshots, or student authorship. Complete the evidence checklist above with real project information.
