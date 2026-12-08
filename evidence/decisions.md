# Decision log (options / choice / why) - REWRITE EVERY ENTRY IN YOUR OWN WORDS
The text below is a starting point written by the AI assistant. You must understand it, change it to match what
YOUR team really decided, and be able to defend it in the discussion.

| Component | Options | Our choice | Why |
|---|---|---|---|
| Log format | CSV with header / JSON lines / pipes | CSV with header, epoch first | awk and the web page can read it with one split; the brain needs only columns |
| Collector language | bash only / bash + python | bash + awk (POSIX awk only) | lab level, runs identically on mawk, gawk and in the container |
| Mood priority | many orders possible | scared > feverish > hungry > tired > worried > sleeping > happy | security and hardware danger first; predictions only matter when nothing is happening now |
| Anti-flicker | none / dwell only / hysteresis + dwell | both | thresholds near the limit make a pet that flaps every 5 s |
| Prediction | moving average / EWMA / linear trend | all three + backtest, choose by MAE; linear must beat the others by 10% | disk fills linearly (trend wins), CPU is noisy (a flat average wins) |
| Extra metric | zombies / open files / users / USB | zombie processes -> feverish | WSL and VMs have no thermal sensor; zombies are easy to create safely for the demo |
| Host access from Docker | pid/network host / bind-mount /proc / run on host | `pid: host` + `network_mode: host` for collector and guard only | needed to see host processes, sockets and counters; mitigated by non-root, read-only filesystem, cap_drop ALL, no-new-privileges, limits |
| Web server | python / nginx / nginx-unprivileged | nginx-unprivileged, read-only | needs no root, serves only the files the page needs (see docker/nginx.conf) |
| Baseline storage | read-only volume / the data volume | the data volume (data/guard) | simple; weakness: malware that can write there could change the baseline (a real deployment keeps it offline) |
| Guard data source for the demo | real logs only / add a demo log | `data/demo-auth.log` (clearly SYNTHETIC) | WSL has no auth.log; real logins must never be faked on a real system |
