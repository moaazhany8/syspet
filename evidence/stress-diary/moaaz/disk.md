# Stress experiment: disk

- Machine: user_moaaz_@WIN-A7PA4N1G53K   (Linux 6.18.33.2-microsoft-standard-WSL2)
- Start: 2026-12-08 01:49:33  (epoch 1796687373)   End: 2026-12-08 01:51:03  (epoch 1796687463)
- What it does: fallocate -l 1G, hold 60s, delete
- Thresholds in effect: CPU_TIRED=70 MEM_TIRED=85 DISK_HUNGRY=10 (free %)

## Commands and times
```
2026-12-08 01:49:33  START experiment 'disk' as user_moaaz_@WIN-A7PA4N1G53K
2026-12-08 01:49:33  df -h /home/user_moaaz_ | tail -n 1  ->  /dev/sdf       1007G  4.6G  952G   1% /
2026-12-08 01:49:33  fallocate -l 1G /home/user_moaaz_/syspet-big.tmp
2026-12-08 01:49:33  holding the file for 60s
2026-12-08 01:50:33  rm /home/user_moaaz_/syspet-big.tmp
2026-12-08 01:50:33  recording the recovery for 30s
```

## Matching lines of history.csv
```
timestamp,cpu_pct,mem_pct,disk_free_pct,load1,temp_c,zombies,listen_ports,rx_kbps,tx_kbps,mood
1796687373,4.5,7.9,99.5,0.33,NA,0,11,0.0,0.0,happy
1796687379,2.8,7.9,99.4,0.30,NA,0,11,0.0,0.0,happy
1796687386,4.8,7.9,99.4,0.33,NA,0,11,0.0,0.0,happy
1796687392,5.1,8.0,99.4,0.47,NA,0,11,0.0,0.0,happy
1796687398,5.2,8.1,99.4,0.51,NA,0,11,0.0,0.0,happy
1796687404,4.3,8.0,99.4,0.47,NA,0,11,0.0,0.0,happy
1796687410,2.5,8.0,99.4,0.48,NA,0,11,0.0,0.0,happy
1796687416,4.0,8.0,99.4,0.44,NA,0,11,0.0,0.0,happy
1796687422,3.8,8.0,99.4,0.40,NA,0,11,0.0,0.0,happy
1796687428,3.8,8.0,99.4,0.45,NA,0,11,0.1,0.1,happy
1796687434,2.2,8.0,99.5,0.41,NA,0,11,0.0,0.0,happy
1796687440,3.9,8.0,99.5,0.43,NA,0,11,0.0,0.0,happy
1796687446,2.2,7.9,99.5,0.40,NA,0,11,0.0,0.0,happy
1796687452,4.7,8.0,99.5,0.36,NA,0,11,0.0,0.0,happy
1796687458,3.6,8.0,99.5,0.33,NA,0,11,0.0,0.0,happy
```

## Mood changes (alerts.log: epoch|old|new|reason)
```
```

## Screenshot

![pet during disk, user_moaaz_@WIN-A7PA4N1G53K](screenshots/disk.png)

## What I noticed

My disk is very big (1007 GB, only 4.6 GB used), so the 1 GB file changed the free space by only 0.1%: from 99.5% to 99.4% while the file existed, and back to 99.5% right after it was deleted (01:50:33). The pet stayed Happy the whole time.
This shows that a 1 GB file can never make the pet Hungry on this machine. With DISK_HUNGRY=10 the pet would only get hungry when about 90% of the disk is used, which is far from our real usage (about 1%), so the threshold is safe and will not give false alarms.
To really test the Hungry mood in the demo we will temporarily raise the threshold (for example DISK_HUNGRY=99) instead of filling hundreds of GB.
