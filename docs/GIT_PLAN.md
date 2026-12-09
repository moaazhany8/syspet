# Git plan (real history only)

This file is a checklist, not proof of Git activity. The project folder supplied for this review has no `.git` directory. The connected GitHub repository currently has 11 branches, 10 merged pull requests, and 38 commits, all dated 2026-12-08. No pull-request review submissions are recorded. The three-week span and independent-review evidence therefore remain unmet in the current GitHub snapshot. Local handoff changes have not been pushed.

The brief asks for: one repository per team, one branch per part (`senses`, `face`, `brain`, `guard-dog`),
pull requests reviewed by ANOTHER member, at least 15 meaningful commits over at least 3 weeks.
Git is 1 mark out of 20. **Never fake dates or rewrite history**: the platform shows the real ones, and
being caught costs far more than the mark. If fewer than 3 weeks are left, make real commits from today and
accept the loss on that single mark; the 13 discussion marks matter much more.

## Current recorded ownership (verify against the actual repository)
| Part | Branch | Owner | Reviewer of the PR |
|---|---|---|---|
| senses | senses | Moaaz | |
| face | face | Moaaz | |
| brain | brain | Moaaz | |
| guard dog | guard-dog | Moaaz | |

## Suggested commit sequence (each one small, each by the member who owns the part)
1. `main`: init repo, README skeleton, .gitignore, .editorconfig
2. `main`: DESIGN.md with decisions A-E (team discussion)
3. `senses`: config/syspet.conf and lib/common.sh
4. `senses`: collector/metrics.sh (cpu, memory, load)
5. `senses`: add disk, network and temperature to metrics.sh
6. `senses`: collector/collect.sh writes history.csv
7. `senses`: status.json written atomically
8. `senses`: first stress experiment evidence
9. `face`: web/index.html and style.css
10. `face`: app.js polls status.json and draws the face
11. `face`: all faces from moods.conf, animations
12. `face`: alerts list and gauges
13. `senses`: collector/mood.sh with hysteresis and dwell
14. `brain`: brain.awk with the three models
15. `brain`: backtest and prediction.json
16. `guard-dog`: ports and file-integrity checks
17. `guard-dog`: failed logins and unknown processes
18. `main`: Dockerfile and docker-compose.yml
19. `face`: report.html and report.js
20. `main`: tests/run.sh and e2e tests
21. `main`: evidence pack (stress diary, bug stories, decisions)
22. `main`: README final, AI_LOG.md final

Rules: conventional messages (`feat(senses): ...`, `fix(guard): ...`), one logical change per commit,
open a PR from your branch into `main`, a different member reviews and merges. Never push straight to main
after the first two commits.

Do not use this suggested sequence to fabricate past commits, dates, branches, reviewers, or team members.

## Connected repository snapshot

Repository: [moaazhany8/syspet](https://github.com/moaazhany8/syspet)

Branches: `main`, `senses`, `face`, `brain`, `guard-dog`, `infra`, `tests`, `docs`, `design-tuning`, `creature`, and `final-docs`.

All ten pull requests are merged, but GitHub reports no submitted reviews for them. The commit count is above 15, but all commits currently have the same calendar date, so the required three-week span is not established. Keep the existing history intact; do not rewrite dates.

The latest Actions run for the current `main` failed at ShellCheck, and its unit/e2e jobs were skipped. The warnings reported in that run have local fixes, but these local changes could not be checked or pushed from this Windows environment.
