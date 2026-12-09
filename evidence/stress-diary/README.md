# Stress diary (every member, on your OWN machine)

At least 3 experiments per member: CPU, disk, memory. The scripts do the boring part; the screenshot
and your own sentences are yours.

1. Start the pet (`scripts/syspet.sh local` or `scripts/syspet.sh up`) and open http://localhost:8080/
2. In another terminal, with your own name:
   ```
   MEMBER=yourname scripts/stress/cpu.sh     # ~2.5 min
   MEMBER=yourname scripts/stress/disk.sh    # ~1.5 min (GB=3 for a bigger bite)
   MEMBER=yourname scripts/stress/mem.sh     # ~1.5 min
   ```
3. While the pet changes mood, take a screenshot. The terminal prompt with your **username and hostname**
   must be visible. Save it as `evidence/stress-diary/yourname/screenshots/<experiment>.png`.
4. Open `evidence/stress-diary/yourname/<experiment>.md` and write what you noticed in your own words.
5. Use these numbers to choose your thresholds in `config/syspet.conf` (explain it in `DESIGN.md`, B).
   Example from the brief: "our CPU idles at 8%, so tired starts at 70%".

Nothing in this folder may be invented or copied from another machine.

Before hand-in, retake screenshots with the final Jathoum page visible. Existing project screenshots elsewhere in `evidence/screenshots/` show an older page title and must not be presented as current SysPet screenshots. The course brief requires these three experiments for every required member; the current diary folder contains Moaaz's entries only.
