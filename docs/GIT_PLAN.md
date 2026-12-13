# Git plan (real history only)

This file is a checklist, not proof of Git activity. The current GitHub repository is the source of truth. The live GitHub `main` branch is the source of truth for its current SHA and commit count; this checklist avoids copying a volatile snapshot. The four required part branches exist. PRs #17, #18, #19, and #20 are merged; PR #16 was closed as a duplicate. The project is a one-person project approved by the TA, and the TA said the three-week span is not a problem for this case.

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

Branches observed in the current GitHub snapshot include: `main`, `senses`, `face`, `brain`, `guard-dog`, `infra`, `tests`, `docs`, `design-tuning`, `creature`, `final-docs`, `docs-refresh`, `polish`, `harden-guard-e2e-login`, and `syspet-updates`.

Pull requests, including the merged hardening PR #15, are present in GitHub. This is a one-person project approved by the TA, so no second-member review is claimed. The TA said the four-day history is not a problem for this case. Keep the existing history intact; do not rewrite dates.

The latest recorded Actions run for the current `main` succeeded, including ShellCheck, unit tests, local E2E, and Compose configuration validation. See the workflow link in the review notes or the GitHub Actions page for the run details. This success covers code and CI only; the student must still explain the implementation and evidence in the discussion.
