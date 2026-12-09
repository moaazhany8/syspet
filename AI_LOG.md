# AI_LOG.md - every use of AI in this project (what I asked, what I kept, what I changed)

The brief allows AI tools for learning if each use is recorded.
Code I cannot explain in the discussion gets zero, so I read and practise every part.

| # | Tool | What I asked | What I kept | What I changed |
|---|---|---|---|---|
| 1 | Claude | Read the brief and write a prompt for an AI coding agent that builds SysPet | the part split, the rule "no fabricated evidence", the config-driven design idea | - |
| 2 | An AI coding agent | Build the whole project from that prompt | the folder idea and a few ideas (atomic JSON write, ASCII faces list) | almost everything was rewritten after the review in #3 |
| 3 | Claude | Review the agent's zip, list what was wrong, then rebuild and test it | the code base: moods with hysteresis and dwell, brain with backtest, 4 guard checks, web page, compose, 72 tests | thresholds from my stress diary, my own creature, bug fixes found while running it |
| 4 | Claude | Evaluate the project against the brief and tell me the steps | the checklist of what was missing (Git, stress diary, bug stories, creature) | I did every step myself on my machine |
| 5 | Claude | Help me run the stress diary (cpu, disk, memory) and write the notes | the commands and the layout of the notes | I ran every experiment, took every screenshot, and checked the numbers against my history.csv (Claude corrected 3 wrong numbers I had written) |
| 6 | Claude | Help me understand 3 real bugs (guard dog false alarms: short-lived processes, baseline mixed between local and Docker, old local loops still running) | the explanations and the fixes | I reproduced each bug, took the screenshots and ran the fixes |
| 7 | Claude | Help me set up Git (repo, branches, pull requests) | the commands | I ran them; the dates are real |
| 8 | Claude | Suggest the seven faces for my creature Jathoum and write DESIGN.md thresholds from my diary | the first draft of the faces and the wording of the table | I chose the creature (Jathoum) and its habit (headache when tired) myself |
| 9 | OpenAI Codex | Review the supplied course brief and project, then repair actionable documentation and operational issues | corrected evidence formatting, ASCII working faces, an explicit submission checklist, mode-specific guard baselines, and tracked local-process cleanup | AI did not create evidence, team approval, Git history, or authorship claims. Student review and explanation are still required. |
| 10 | Big Pickle (OpenCode) | Redesign the live page so the pet looks like a polished night creature, and check the project against the course brief | the animated SVG creature, mood colours and animations, nine live gauges, forecast and alert cards, the seven-face gallery, and the responsive/print styles | I kept the existing data files and ASCII faces, fixed the unused `face` ShellCheck warning, and tested the page and report in a browser. I did not invent stress evidence, screenshots, Git history or face authorship. |
| 11 | Big Pickle (OpenCode) | Write a script that shows all seven moods on the page, one every 15 seconds, to screenshot each face | `scripts/demo-moods.sh` (writes a demo `status.json`, refuses to run while the collector is up, can hold one mood or play a chosen list, and restores the previous file on Ctrl-C) | I tested all modes in a shell and in a browser: the full tour moved through the moods with the right face and colour, a single mood stayed put, a chosen list played in order, an unknown name was rejected, and the page returned to offline after the file was restored. Real screenshots and the course evidence are still the student's job. |

Before submission, verify historical entries above against what actually happened and add any missing AI use. The course brief requires AI uses to be recorded honestly and understood by the student.
