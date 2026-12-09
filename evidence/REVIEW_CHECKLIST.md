# Submission checklist

This compares the current project copy with the course brief. It does not replace evidence from the student or the TA.

- [ ] **Creature registration:** confirm Jathoum and its sketch with the TA; keep the actual registration evidence.
- [ ] **Student-drawn face:** draw at least one of the seven ASCII faces personally and update the face-author table in `README.md`. The current faces are working expressions; earlier project notes say AI suggested the first draft.
- [ ] **Stress diary:** run CPU, disk, and memory experiments on every required member's own machine. Include commands and times, a screenshot of the final Jathoum page showing username and hostname, and matching history rows.
- [ ] **Screenshots:** existing `evidence/screenshots/bug*.png` images show the older page title Delta Dabbler. Retake them with the final Jathoum project; do not edit old images to make them look current.
- [ ] **Bug stories:** confirm and rewrite all three drafts in `bug-stories.md` in the student's own words, with matching real screenshots.
- [ ] **Design and decisions:** review `DESIGN.md` and `decisions.md`; make sure each explanation is accurate and the student can explain it.
- [ ] **Git:** the connected repository has 11 branches, 10 merged PRs, and 38 commits, all dated 2026-12-08; no review submissions are recorded. The required three-week span and reviewer evidence are not present in this snapshot. The local folder has no `.git` directory and these local changes have not been pushed. Never invent commit dates or reviewers.
- [ ] **CI:** the latest main-branch workflow failed at ShellCheck; unit and end-to-end jobs were skipped. The unused `face` variable reported there is now fixed locally, but the workflow still needs a Linux rerun. See [the workflow run](https://github.com/moaazhany8/syspet/actions/runs/48186714989).
- [ ] **Run and discuss:** run unit tests, local end-to-end, ShellCheck, Docker Compose on a clean supported machine, and inspect the page in a browser. Practise one live code change and explain lines from all four parts.
