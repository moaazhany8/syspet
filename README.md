# SysPet - your computer has feelings

SysPet turns the health of your own machine into a small creature on a web page (Operating Systems, Project 12).
The creature is **Jathoum** (جاثوم), a night creature from Arab folklore with two horns that sits on your chest. When it is tired it gets a headache.

```
collector (senses)  -> data/history.csv, status.json, alerts.log   -> web page (face) + report
brain               -> data/prediction.json (30 minutes ahead)     -> "worried"
guard dog           -> data/guard-events.log                        -> "scared"
```

## Team and owners (I work alone, approved by the TA, so I own all four parts)

| Part | Owner | Branch | Drew these faces |
|---|---|---|---|
| The senses (collector) | Moaaz | senses | all 7 faces: first draft suggested by Claude (see AI_LOG.md) |
| The face and skeleton (web, compose, README) | Moaaz | face | (same) |
| The brain (prediction) | Moaaz | brain | (same) |
| The guard dog | Moaaz | guard-dog | (same) |

## Run it

Needs: Linux, WSL Ubuntu or a VM; bash, awk, python3. For Docker: Docker Engine or Docker Desktop with compose v2.

```bash
# 1. no Docker at all: three loops + web page
scripts/syspet.sh local            # open http://localhost:8080/   (Ctrl-C stops everything)

# 2. Docker (clean machine, no manual steps)
scripts/syspet.sh up               # = docker compose up --build -d, with your uid so ./data is writable
scripts/syspet.sh logs             # follow the logs
scripts/syspet.sh down

# tests
scripts/syspet.sh test             # 72 unit tests, ~5 s, no Docker
bash tests/e2e-local.sh            # real collector loop on a fake /proc, ~20 s
bash tests/e2e-docker.sh           # compose end-to-end (needs Docker, see "Honest status")
scripts/syspet.sh verify           # our numbers vs top / free / df
```

If you edit files on Windows, keep line endings LF (`.gitattributes` and `.editorconfig` already ask for it);
a CRLF in a `.sh` file gives errors like `$'\r': command not found`.

## Where things are

```
config/syspet.conf   every knob: interval, thresholds (enter AND leave), paths      <- live changes start here
config/moods.conf    name|face|sentence|priority   (read by the collector AND the web page)
lib/common.sh        config loading, atomic_write, rotate_file                       shared
collector/           metrics.sh (one function per metric), mood.sh (resolver), collect.sh (loop)   senses
brain/               brain.awk (3 models + backtest + z-score), brain.sh, backtest.sh             brain
guard/               guard.sh, emit.sh, checks/{ports,files,logins,procs}.sh                       guard dog
web/                 index.html, style.css, app.js, report.html, report.js                          face
docker-compose.yml, Dockerfile, docker/nginx.conf                                                  face (skeleton)
scripts/             syspet.sh, serve.sh, verify-metrics.sh, mood-check.sh, stress/*, trigger-*
tests/               run.sh (unit), e2e-local.sh, e2e-docker.sh, fixtures/ (SYNTHETIC)
evidence/            stress-diary/, bug-stories.md, decisions.md      <- YOURS, must come from your machines
study/               LIVE_CHANGE_PLAYBOOK.md, EXPLAIN_A_LINE.md, QA_BANK.md, research-notes.md
```

## The seven "minimum version" items

| # | Requirement | Where |
|---|---|---|
| 1 | collector writes a log line every N seconds | `collector/collect.sh` -> `data/history.csv` (N = `INTERVAL`) |
| 2 | web page with face, live numbers, last 5 alerts | `web/index.html`, `app.js` |
| 3 | alert when a threshold is crossed (screen + alerts.log) | every mood change is written to `data/alerts.log` and listed on the page |
| 4 | brain prints a prediction with a reason | `brain/brain.sh --once`, `data/prediction.json` ("reason") |
| 5 | at least 2 guard-dog checks | 4: ports, files (sha256), failed logins, unknown busy process |
| 6 | `docker compose up` works on a clean machine | `docker-compose.yml` (see Honest status) |
| 7 | HTML report of the last hour | `web/report.html` (summary table, minutes per mood, 2 SVG charts) |

## Demo and discussion kit

```bash
scripts/syspet.sh stress cpu       # tired   (set MEMBER=yourname; also writes the evidence file)
scripts/syspet.sh trigger zombie   # feverish (our extra metric, no sensor needed)
scripts/syspet.sh trigger port     # scared: new listening port
scripts/syspet.sh trigger file     # scared: watched file changed   (then: trigger file --restore)
scripts/syspet.sh trigger process  # scared: unknown process burning CPU
scripts/syspet.sh trigger login    # scared: 6 SYNTHETIC failed logins (then: trigger login --clear)
scripts/syspet.sh accept [local]   # approve the current ports/files as normal
bash brain/backtest.sh            # why this model fits OUR data
scripts/mood-check.sh CPU_PCT=85   # what would the pet feel with these numbers?
```
Study files for the 25-minute discussion are in `study/` (live-change recipes that were run and checked).

## Before the discussion (these cannot be done by a tool)

1. Register the creature name and sketch with your TA, redraw the 7 faces (each member at least one) in `config/moods.conf`.
2. Every member runs the 3 stress experiments on their own machine and adds screenshots (`evidence/stress-diary/README.md`).
3. Tune the thresholds from your diary, write them in `DESIGN.md` (B) and `config/syspet.conf`.
4. Rewrite `evidence/decisions.md` in your own words; write 3 real bug stories; edit `AI_LOG.md` honestly.
5. Real Git history: one branch per part, PRs reviewed by another member (`docs/GIT_PLAN.md`).
6. Run `scripts/syspet.sh accept` once when your machine is in its normal state, then practise the live-change recipes.

## Honest status (what was and was not verified)

Verified by running it (Linux sandbox, mawk 1.3.4, bash 5.2): all unit tests, the local end-to-end run (mood changes,
alerts, guard event -> scared, prediction -> worried, clean SIGTERM), the metric cross-check against top/free/df, the
zombie/port/file/login/process triggers, the web server serving every file the page reads, and `app.js` against real
data in a fake DOM.

NOT verified here (no Docker, no ShellCheck, no real browser or sensors in the sandbox):
`docker compose up` (the compose YAML parses; image names and tags are from memory), host-mode behaviour of
collector/guard, the page in a real browser, `ss` and `/var/log/auth.log` on a real machine, temperature on real hardware.
Run `bash tests/e2e-docker.sh` and `shellcheck -x lib/*.sh collector/*.sh brain/*.sh guard/*.sh guard/checks/*.sh scripts/*.sh scripts/stress/*.sh tests/*.sh`
and fix what they report. Docker Desktop caveats: "host" means the Linux VM; `network_mode: host` must be enabled in
Docker Desktop settings, otherwise ports and network numbers describe the container only.
