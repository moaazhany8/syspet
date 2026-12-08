# Stress experiment: cpu

- Machine: user_moaaz_@WIN-A7PA4N1G53K   (Linux 6.18.33.2-microsoft-standard-WSL2)
- Start: 2026-12-08 01:32:05  (epoch 1796686325)   End: 2026-12-08 01:34:36  (epoch 1796686476)
- What it does: 12 x 'yes > /dev/null' for 120s
- Thresholds in effect: CPU_TIRED=70 MEM_TIRED=85 DISK_HUNGRY=10 (free %)

## Commands and times
```
2026-12-08 01:32:05  START experiment 'cpu' as user_moaaz_@WIN-A7PA4N1G53K
2026-12-08 01:32:05  yes > /dev/null &      (pid 52219)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52221)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52223)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52225)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52227)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52229)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52231)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52233)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52235)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52237)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52241)
2026-12-08 01:32:05  yes > /dev/null &      (pid 52244)
2026-12-08 01:32:05  waiting 120s while the pet should get tired
2026-12-08 01:34:05  kill 12 yes process(es): done
2026-12-08 01:34:05  recording the recovery for 30s
```

## Matching lines of history.csv
```
timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood
1796686324,10.8,10.2,99.5,1.58,NA,0,11,0.0,0.0,scared
1796686331,87.1,10.1,99.5,2.49,NA,0,11,0.0,0.0,scared
1796686338,99.9,10.2,99.5,3.33,NA,0,11,0.0,0.0,scared
1796686345,99.8,10.4,99.5,4.97,NA,0,11,0.0,0.0,scared
1796686351,99.7,10.5,99.5,5.62,NA,0,11,0.0,0.0,scared
1796686358,99.8,10.7,99.5,6.21,NA,0,11,0.0,0.0,scared
1796686364,99.8,11.0,99.5,7.33,NA,0,11,0.0,0.0,scared
1796686371,99.5,11.2,99.5,7.87,NA,0,11,0.0,0.0,scared
1796686378,99.8,11.1,99.5,8.60,NA,0,11,0.0,0.0,tired
1796686385,99.9,11.3,99.5,9.36,NA,0,11,0.0,0.0,tired
1796686392,99.7,11.4,99.5,9.65,NA,0,11,0.1,0.1,tired
1796686400,99.7,11.5,99.5,10.64,NA,0,11,0.0,0.0,tired
1796686407,99.8,11.1,99.5,10.83,NA,0,11,0.0,0.0,tired
1796686414,99.4,11.0,99.5,11.25,NA,0,11,0.0,0.0,tired
1796686421,99.8,11.3,99.5,11.39,NA,0,11,0.0,0.0,tired
1796686429,99.8,10.2,99.5,11.44,NA,0,11,0.0,0.0,tired
1796686436,99.8,10.1,99.5,11.83,NA,0,11,0.0,0.0,tired
1796686443,99.9,10.1,99.5,11.84,NA,0,11,0.0,0.0,tired
1796686449,42.9,9.9,99.5,11.07,NA,0,11,0.0,0.0,tired
1796686455,2.0,9.9,99.5,10.18,NA,0,11,0.0,0.0,tired
1796686461,4.3,9.5,99.5,9.37,NA,0,11,0.0,0.0,tired
1796686467,3.5,9.4,99.5,8.70,NA,0,11,0.0,0.0,tired
1796686473,3.0,9.4,99.5,8.00,NA,0,11,0.0,0.0,tired
```

## Mood changes (alerts.log: epoch|old|new|reason)
```
1796686378|scared|tired|CPU 99.8% / load 8.60 / memory 11.1% (limits 70% / 3.0 / 85%)
```

## Screenshot

![pet during cpu, user_moaaz_@WIN-A7PA4N1G53K](screenshots/cpu.png)

## What I noticed

When the PC was idle the CPU was around 3-11%. With 12 "yes" processes it jumped to 87% in 6 seconds and stayed at about 99.8%. The load average climbed to a peak of 11.84.
The pet did not turn Tired right away. It was still Scared for the first 53 seconds because the guard dog wrongly flagged the "ps" process, and Scared has a higher priority. It became Tired at 01:32:58.
After the processes were killed (01:34:05) the CPU dropped to about 3% within 15 seconds, but the load average was still 8.00 at the end, so the pet stayed Tired during the recovery.
Idle CPU (3-11%) and busy CPU (99.8%) are far from 70%, so our threshold of 70% separates them well.
