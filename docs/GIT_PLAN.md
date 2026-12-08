# Git plan (real history only)

The brief asks for: one repository per team, one branch per part (`senses`, `face`, `brain`, `guard-dog`),
pull requests reviewed by ANOTHER member, at least 15 meaningful commits over at least 3 weeks.
Git is 1 mark out of 20. **Never fake dates or rewrite history**: the platform shows the real ones, and
being caught costs far more than the mark. If fewer than 3 weeks are left, make real commits from today and
accept the loss on that single mark; the 13 discussion marks matter much more.

## Who owns what (fill in, then write it in README.md)
| Part | Branch | Owner | Reviewer of the PR |
|---|---|---|---|
| senses | senses | | |
| face | face | | |
| brain | brain | | |
| guard dog | guard-dog | | |

(Team of 3: one member owns two parts. The brief requires 3-4 members.)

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
