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
- [ ] **Student-drawn face:** draw at least one of the seven ASCII faces personally and update the face-author table in `README.md`. The current faces are working expressions; earlier project notes say AI suggested the first draft.
- [ ] **Stress diary:** run CPU, disk, and memory experiments on every required member's own machine. Include commands and times, a screenshot of the final Jathoum page showing username and hostname, and matching history rows.
- [ ] **Screenshots:** existing `evidence/screenshots/bug*.png` images show the older page title Delta Dabbler. Retake them with the final Jathoum project; do not edit old images to make them look current.
- [ ] **Bug stories:** confirm and rewrite all three drafts in `bug-stories.md` in the student's own words, with matching real screenshots.
- [ ] **Design and decisions:** review `DESIGN.md` and `decisions.md`; make sure each explanation is accurate and the student can explain it.
- [ ] **Git:** check `git log` before submitting (the dates must stay real; never edit them) and keep committing real work until the deadline.
- [x] **CI:** the latest recorded GitHub Actions run on `main` is green; check it again immediately before submission.
- [ ] **Run and discuss:** inspect the page in a browser on the supported machine, practise one live code change, and explain lines from all four parts. Docker is optional for this handoff and is not counted as a missing requirement here.

See `evidence/HANDIN_PLAN.md` for the exact remaining file-by-file actions. Do not mark an item complete from a template alone.
