# Submission checklist

This compares the current project copy with the course brief. It does not replace evidence from the student or the TA.

## Verified in the repository or CI

- [x] Four implementation parts are present: collector/senses, face/web, brain, and guard dog.
- [x] The current test suite reports 74 unit tests passed and the local E2E reports 18 checks passed.
- [x] The latest recorded GitHub Actions run for `main` is green.
- [x] Temperature code reads real `/sys` thermal zones and returns `NA` when unavailable; it does not generate random temperature data.
- [x] The report page contains the last-hour summary, mood minutes, and CPU/memory and disk charts.

These checks are code/CI verification only. They are not a substitute for personal experiment evidence or a live discussion.

## Still required from the student

- [x] **Creature registration:** the user confirms that the TA approved Jathoum. Keep the actual confirmation/sketch file if the course asks for an attachment.
- [x] **Student-drawn face:** Moaaz confirms he drew the Worried face; PR #18 updates the face-author table and includes the rendered-face gallery. Merge PR #18 before the final hand-in so the code, table, and image are together.
- [x] **Stress diary:** Moaaz has CPU, disk, and memory experiments recorded. The CPU, disk, and memory captures show the final Jathoum page beside the terminal with username and hostname, and their notes identify matching history rows. The supplementary `cpu-page-tired.png` is page-only; the complete CPU proof is `cpu.png`.
- [x] **Historical bug screenshots:** keep `evidence/screenshots/bug*.png` labelled as historical Delta Dabbler captures. Do not relabel or discard them. The current Jathoum stress screenshots are tracked separately under `evidence/stress-diary/moaaz/screenshots/`.
- [ ] **Bug stories:** confirm and rewrite all three drafts in `bug-stories.md` in the student's own words, with matching real screenshots.
- [ ] **Design and decisions:** review `DESIGN.md` and `decisions.md`; make sure each explanation is accurate and the student can explain it.
- [ ] **Git:** check `git log` before submitting (the dates must stay real; never edit them) and keep committing real work until the deadline.
- [x] **CI:** the latest recorded GitHub Actions run on `main` is green; check it again immediately before submission.
- [ ] **Run and discuss:** inspect the page in a browser on the supported machine, practise one live code change, and explain lines from all four parts. Docker is optional for this handoff and is not counted as a missing requirement here.

See the README section “Evidence still needed for the course hand-in” and confirm the exact hand-in format against the course brief. Do not mark an item complete from a template alone.
