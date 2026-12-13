# Evidence hand-in plan

This file separates facts already verified in the repository from evidence that only the student can create. It is a working plan, not evidence by itself. Never fill a blank with an invented name, timestamp, measurement, screenshot, review, or TA confirmation.

## Already verified

The current `main` implementation has all four parts. The unified-tree verification produced 82 passed unit tests and 18 passed local E2E checks. Bash syntax checks and both JavaScript syntax checks passed. The temperature reader uses real `/sys` thermal data and returns `NA` if no sensor exists. The web report contains the last-hour tables and charts. These facts can be cited as code/CI verification, not as personal stress-diary evidence.

## Student actions before submission

1. **Creature and authorship:** Moaaz confirms that the TA approved Jathoum and that he drew the Worried face. PR #18 records the face authorship and includes its gallery; it is merged. Keep the actual registration/sketch proof if the course asks for an attachment.
2. **Stress diary:** complete for this one-person project. PR #17 contains Moaaz's CPU, disk, and memory notes and current Jathoum screenshots. The captures show terminal username and hostname, and the notes identify matching history rows.
3. **Bug stories:** PR #19 contains the three final bug stories based on recorded events and is merged. Two stories were drafted with Manus assistance, which is recorded in `AI_LOG.md`; Moaaz checked the evidence and must be able to explain every story in his own words. Existing `evidence/screenshots/` images are historical Delta Dabbler captures; do not relabel them as current Jathoum proof. Check the original course brief or TA's instructions for the exact screenshot format before deciding whether any new capture is required.
4. **Decision log:** PR #19 contains the decision record. Moaaz has reviewed the thresholds against his diary and must be able to explain the reasons in his own words. Keep the `AI_LOG.md` disclosure.
5. **Git and discussion:** the required branches and PRs exist. Moaaz received the TA's approval to work alone, and the TA said the three-week span is not a problem for this case. Keep all dates real. Practise a live threshold change and a short explanation of each part.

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

Moaaz’s CPU, disk, and memory stress evidence is complete for the one-person project. PR #18 contains the Worried-face authorship update and gallery, and is merged. The three bug stories are finalized, and Manus assistance is disclosed in `AI_LOG.md`. The TA approved the solo-project arrangement and said the three-week span is not a problem. Keep all dates, screenshots, and explanations tied to real project records.
