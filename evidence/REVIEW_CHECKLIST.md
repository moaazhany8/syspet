# Submission checklist

This compares the current project copy with the course brief. It does not replace evidence from the student or the TA.

## Verified in the repository or CI

- [x] Four implementation parts are present: collector/senses, face/web, brain, and guard dog.
- [x] The unified-tree verification reports 82 unit tests passed and the local E2E reports 18 checks passed.
- [x] The latest recorded GitHub Actions run for `main` is green.
- [x] Temperature code reads real `/sys` thermal zones and returns `NA` when unavailable; it does not generate random temperature data.
- [x] The report page contains the last-hour summary, mood minutes, and CPU/memory and disk charts.

These checks are code/CI verification only. They are not a substitute for personal experiment evidence or a live discussion.

## Still required from the student

- [x] **Creature registration:** the user confirms that the TA approved Jathoum. Keep the actual confirmation/sketch file if the course asks for an attachment.
- [x] **Student-drawn face:** Moaaz confirms he drew the Worried face; PR #18 updates the face-author table and includes the rendered-face gallery; it is merged so the code, table, and image are together.
- [x] **Stress diary:** Moaaz has CPU, disk, and memory experiments recorded. The CPU, disk, and memory captures show the final Jathoum page beside the terminal with username and hostname, and their notes identify matching history rows. The supplementary `cpu-page-tired.png` is page-only; the complete CPU proof is `cpu.png`.
- [x] **Historical bug screenshots:** keep `evidence/screenshots/bug*.png` labelled as historical Delta Dabbler captures. Do not relabel or discard them. The current Jathoum stress screenshots are tracked separately under `evidence/stress-diary/moaaz/screenshots/`.
- [x] **Bug stories:** three final stories are documented in `bug-stories.md`, with matching historical screenshots and AI assistance disclosed in `AI_LOG.md`; Moaaz must explain them in the discussion.
- [x] **Design and decisions:** `DESIGN.md` and `decisions.md` record the current choices and thresholds; Moaaz must explain each choice in the discussion.
- [x] **Git:** branches and pull requests are recorded. The TA approved the one-person arrangement and said the three-week span is not a problem for this case; dates remain unchanged.
- [x] **CI:** the latest recorded GitHub Actions run on `main` is green; check it again immediately before submission.
- [ ] **Run and discuss:** inspect the page in a browser on the supported machine, practise one live code change, and explain lines from all four parts. Docker is optional for this handoff and is not counted as a missing requirement here.

See `evidence/HANDIN_PLAN.md` for the exact remaining file-by-file actions. Do not mark an item complete from a template alone.
