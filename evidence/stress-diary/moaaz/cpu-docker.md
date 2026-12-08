# Stress experiment: cpu

- Machine: user_moaaz_@WIN-A7PA4N1G53K   (Linux 6.18.33.2-microsoft-standard-WSL2)
- Start: 2026-12-09 01:10:17  (epoch 1796771417)   End: 2026-12-09 01:12:48  (epoch 1796771568)
- What it does: 12 x 'yes > /dev/null' for 120s
- Thresholds in effect: CPU_TIRED=70 MEM_TIRED=85 DISK_HUNGRY=10 (free %)

## Commands and times
```
2026-12-09 01:10:17  START experiment 'cpu' as user_moaaz_@WIN-A7PA4N1G53K
2026-12-09 01:10:17  yes > /dev/null &      (pid 2029)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2031)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2033)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2035)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2037)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2039)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2041)
2026-12-09 01:10:17  yes > /dev/null &      (pid 2043)
2026-12-09 01:10:18  yes > /dev/null &      (pid 2045)
2026-12-09 01:10:18  yes > /dev/null &      (pid 2047)
2026-12-09 01:10:18  yes > /dev/null &      (pid 2049)
2026-12-09 01:10:18  yes > /dev/null &      (pid 2051)
2026-12-09 01:10:18  waiting 120s while the pet should get tired
2026-12-09 01:12:18  kill 12 yes process(es): done
2026-12-09 01:12:18  recording the recovery for 30s
```

## Matching lines of history.csv
```
timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood
1796771413,2.7,7.1,89.5,0.64,NA,0,10,15.3,7.7,happy
1796771419,34.7,7.2,89.5,1.50,NA,0,10,27.4,12.1,happy
1796771427,99.4,7.2,89.5,2.35,NA,0,10,17.3,8.7,happy
1796771434,99.7,7.3,89.5,3.83,NA,0,10,19.3,6.1,tired
1796771441,99.0,7.3,89.5,4.56,NA,0,10,20.3,10.3,tired
1796771449,99.6,7.3,89.5,5.71,NA,0,10,21.7,10.3,tired
1796771456,99.8,7.3,89.5,6.21,NA,0,10,15.1,5.4,tired
1796771463,99.6,7.3,89.5,6.68,NA,0,10,21.3,8.0,tired
1796771470,99.3,7.3,89.5,7.94,NA,0,10,24.7,11.5,tired
1796771477,99.0,7.8,89.5,8.34,NA,0,10,15.2,5.3,tired
1796771484,98.8,7.8,89.5,9.07,NA,0,10,21.4,11.6,tired
1796771492,99.6,7.9,89.5,9.38,NA,0,10,11.5,2.9,tired
1796771500,98.8,7.8,89.5,10.10,NA,0,10,13.5,7.9,tired
1796771508,99.3,7.8,89.5,10.65,NA,0,10,2.1,2.4,tired
1796771516,98.8,7.7,89.5,11.17,NA,0,10,14.8,9.0,tired
1796771524,99.3,7.7,89.5,11.62,NA,1,10,4.2,4.3,tired
1796771532,99.4,7.7,89.5,11.65,NA,0,10,2.8,2.9,tired
1796771539,77.0,7.7,89.5,10.82,NA,0,10,6.7,6.9,tired
1796771546,7.8,7.8,89.5,9.96,NA,0,10,8.5,8.7,tired
1796771553,4.3,7.8,89.5,9.16,NA,0,10,5.7,5.8,tired
1796771560,5.9,7.8,89.5,7.83,NA,0,10,0.1,0.1,tired
1796771566,8.9,7.7,89.5,7.28,NA,0,10,11.0,11.2,tired
```

## Mood changes (alerts.log: epoch|old|new|reason)
```
1796771434|happy|tired|CPU 99.7% / load 3.83 / memory 7.3% (limits 70% / 3.0 / 85%)
```

## Screenshot  (TODO - you must add it yourself)
Take it WHILE the pet changes mood. The terminal prompt with your username and hostname must be visible.

![pet during cpu, user_moaaz_@WIN-A7PA4N1G53K](screenshots/cpu.png)

## What I noticed (write 2-3 sentences in your own words)

TODO
