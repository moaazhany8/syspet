# Evidence hand-in plan

This file separates facts already verified in the repository from evidence that only the student can create. It is a working plan, not evidence by itself. Never fill a blank with an invented name, timestamp, measurement, screenshot, review, or TA confirmation.

## Already verified

The current `main` implementation has all four parts. The sandbox rerun produced 74 passed unit tests and 18 passed local E2E checks. Bash syntax checks and both JavaScript syntax checks passed. The temperature reader uses real `/sys` thermal data and returns `NA` if no sensor exists. The web report contains the last-hour tables and charts. These facts can be cited as code/CI verification, not as personal stress-diary evidence.

## Student actions before submission

1. **Creature and authorship:** the user confirms that the TA approved Jathoum. Keep the actual registration/sketch proof if the course asks for an attachment. Draw at least one mood face personally, then replace `Pending student drawing and attribution` in `README.md` with the real author and mood.
2. **Stress diary:** for each required member, create `evidence/stress-diary/<real-name>/` with `cpu.md`, `disk.md`, `mem.md`, and a `screenshots/` directory. Run the three experiments on that member's own machine. Each note must contain the real command, date/time, username, hostname, observed mood, and matching history rows. The screenshot must show the final Jathoum page plus the terminal username and hostname.
3. **Bug stories:** for each of the three stories, confirm the event on the real project machine, write the explanation in the student's own words, and attach a matching before/after screenshot. The existing `evidence/screenshots/` images are historical Delta Dabbler images and must not be relabeled as current proof.
4. **Decision log:** rewrite the reasons in `evidence/decisions.md` in the student's own words and ensure the thresholds match the real diary. Keep the `AI_LOG.md` disclosure.
5. **Git and discussion:** keep all dates real, retain the four part branches and PRs, and only claim another-member review if GitHub shows a submitted review. Practise a live threshold change and a short explanation from each part.

## Suggested capture procedure

From the repository root on the student's machine:

```bash
printf 'user=%s host=%s time=%s\n' "$USER" "$(hostname)" "$(date -Is)"
MEMBER=<real-name> scripts/stress/cpu.sh
MEMBER=<real-name> scripts/stress/disk.sh
MEMBER=<real-name> scripts/stress/mem.sh
bash scripts/syspet.sh test
bash tests/e2e-local.sh
```

Replace `<real-name>`; do not commit the literal placeholder. Copy only real observations into the diary. Python and Docker are optional for this handoff; do not add them to the core evidence requirements.

## Current honest status

The repository currently contains Moaaz's diary folder and historical screenshots, but it does not yet contain complete final evidence for every required member. This status should remain visible until the real files are supplied.
