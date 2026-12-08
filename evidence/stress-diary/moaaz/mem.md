# \# Stress experiment: mem

# 

# \- Machine: user\_moaaz\_@WIN-A7PA4N1G53K   (Linux 6.18.33.2-microsoft-standard-WSL2)

# \- Start: 2026-12-08 01:54:56  (epoch 1796687696)   End: 2026-12-08 01:57:30  (epoch 1796687850)

# \- What it does: allocate \~12629 MB (target 88% used), hold 60s

# \- Thresholds in effect: CPU\_TIRED=70 MEM\_TIRED=85 DISK\_HUNGRY=10 (free %)

# 

# \## Commands and times

# ```

# 2026-12-08 01:54:56  START experiment 'mem' as user\_moaaz\_@WIN-A7PA4N1G53K

# 2026-12-08 01:54:56  allocating 12629 MB to reach \~88% used (pages are touched, so the memory is really used)

# 2026-12-08 01:54:56  python3 allocator started (pid 97379), holding 60s

# 2026-12-08 01:57:00  allocator finished, memory freed

# 2026-12-08 01:57:00  recording the recovery for 30s

# ```

# 

# \## Matching lines of history.csv

# ```

# timestamp,cpu\_pct,mem\_pct,disk\_free\_pct,load1,temp\_c,zombies,listen\_ports,rx\_kbps,tx\_kbps,mood

# 1796687693,1.8,8.2,99.5,0.34,NA,0,11,0.0,0.0,happy

# 1796687699,9.8,13.1,99.5,0.31,NA,0,11,0.0,0.0,happy

# 1796687705,10.9,21.5,99.5,0.50,NA,0,11,0.0,0.0,happy

# 1796687711,11.7,29.7,99.5,0.54,NA,0,11,0.0,0.0,happy

# 1796687717,10.1,38.3,99.5,0.58,NA,0,11,0.0,0.0,happy

# 1796687723,11.7,47.0,99.5,0.61,NA,0,11,0.0,0.0,happy

# 1796687729,11.4,55.4,99.5,0.64,NA,0,11,0.0,0.0,happy

# 1796687735,11.8,63.6,99.5,0.85,NA,0,11,0.0,0.0,happy

# 1796687741,13.2,71.0,99.5,0.94,NA,0,11,0.0,0.0,happy

# 1796687747,10.7,79.5,99.5,0.95,NA,0,11,0.0,0.0,happy

# 1796687753,12.8,83.7,99.5,0.95,NA,0,11,0.0,0.0,happy

# 1796687759,8.4,86.7,99.5,0.96,NA,0,11,0.0,0.0,happy

# 1796687765,4.5,86.7,99.5,0.97,NA,0,11,0.0,0.0,tired

# 1796687771,2.1,86.7,99.5,0.89,NA,0,11,0.0,0.0,tired

# 1796687777,3.5,86.7,99.5,0.82,NA,0,11,0.0,0.0,tired

# 1796687783,2.3,86.7,99.5,0.75,NA,0,11,0.0,0.0,tired

# 1796687789,2.8,86.7,99.5,0.69,NA,0,11,0.0,0.0,tired

# 1796687796,6.3,86.7,99.5,0.67,NA,0,11,0.0,0.0,tired

# 1796687802,3.6,86.8,99.5,0.61,NA,0,11,0.0,0.0,tired

# 1796687808,4.0,86.8,99.5,0.64,NA,0,11,0.0,0.0,tired

# 1796687814,2.2,86.8,99.5,0.59,NA,0,11,0.0,0.0,tired

# 1796687820,7.7,8.2,99.5,0.66,NA,0,11,0.0,0.0,tired

# 1796687826,4.8,6.8,99.5,0.69,NA,0,11,0.0,0.0,happy

# 1796687833,5.1,6.8,99.5,0.63,NA,0,11,0.0,0.0,happy

# 1796687839,4.3,7.7,99.5,0.58,NA,0,11,0.0,0.0,happy

# 1796687845,2.4,6.9,99.5,0.54,NA,0,11,0.0,0.0,happy

# ```

# 

# \## Mood changes (alerts.log: epoch|old|new|reason)

# ```

# 1796687765|happy|tired|CPU 4.5% / load 0.97 / memory 86.7% (limits 70% / 3.0 / 85%)

# 1796687826|tired|happy|Everything is below the warning levels

# ```

# 

# \## Screenshot

# 

# !\[pet during mem, user\_moaaz\_@WIN-A7PA4N1G53K](screenshots/mem.png)

# 

# \## What I noticed

# 

# At idle my memory is about 8%. The allocator pushed it up to 86.7% in about a minute (from 8.2% at 01:54:53 to 86.7% at 01:55:59), while the CPU stayed at 10-13% and the load average stayed under 1.

# The pet turned Tired at 01:56:05, one sample after memory crossed the 85% limit, because a new mood must win 2 samples in a row (DWELL=2). This time the only reason was memory: the CPU was 4.5% and the load was 0.97, both far below their limits.

# When the memory was freed (memory dropped to 8.2% at 01:57:00) the pet needed one more sample to become Happy again (01:57:06). Idle memory (8%) and stressed memory (86.7%) are far apart, so MEM\_TIRED=85 does not give false alarms on this machine.

