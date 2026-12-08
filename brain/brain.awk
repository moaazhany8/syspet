# Purpose: BRAIN - learn what is "normal" from history.csv and predict cpu, memory and free disk
#          30 minutes ahead with three simple models, picking the best one by backtesting.
#          mode=forecast prints prediction JSON; mode=backtest prints the comparison table.
# Models (all explainable on paper):
#   ewma   smoothed level: s = alpha*new + (1-alpha)*s        -> forecast = that level (no trend)
#   sma    average of the last `win` points                   -> forecast = that average (no trend)
#   linear least-squares line through the last `win` points   -> forecast = line value at +horizon
# Backtest: walk through OUR history; at each window predict `bt` samples ahead, compare with what
#   really happened, average the absolute errors (MAE). The model with the lowest MAE wins.
# Written in POSIX awk, so it runs the same on mawk (Ubuntu/Debian), gawk and busybox.
# Owner: brain

BEGIN { FS = ","; split("cpu_pct mem_pct disk_free_pct", NAME, " "); split("ewma sma linear", MODEL, " ") }

$1 == "timestamp" { for (i = 1; i <= NF; i++) col[$i] = i; next }          # header row -> column numbers
$1 ~ /^[0-9]+$/ && ("cpu_pct" in col) {                                    # data row
  n++; T[n] = $1 / 60                                                      # time in minutes
  for (k = 1; k <= 3; k++) { v = $(col[NAME[k]]); V[k, n] = (v == "NA") ? 0 : v + 0 }
}

function clamp(x) { return x < 0 ? 0 : (x > 100 ? 100 : x) }
function abs(x)   { return x < 0 ? -x : x }
function first(last) { return (last - win + 1 < 1) ? 1 : last - win + 1 }

function level_sma(k, last,   i, s, c) {
  for (i = first(last); i <= last; i++) { s += V[k, i]; c++ }
  return s / c
}
function level_ewma(k, last,   i, s) {
  s = V[k, first(last)]
  for (i = first(last) + 1; i <= last; i++) s = alpha * V[k, i] + (1 - alpha) * s
  return s
}
# lin: least squares y = LA + LB*x where x = minutes since the last point (so LA = value "now").
function lin(k, last,   i, c, x, sx, sy, sxx, sxy, den) {
  for (i = first(last); i <= last; i++) {
    x = T[i] - T[last]; c++; sx += x; sy += V[k, i]; sxx += x * x; sxy += x * V[k, i]
  }
  den = c * sxx - sx * sx
  LB = (den > 1e-12) ? (c * sxy - sx * sy) / den : 0
  LA = (sy - LB * sx) / c
}
function predict(model, k, last, minutes) {
  if (model == "sma")  return clamp(level_sma(k, last))
  if (model == "ewma") return clamp(level_ewma(k, last))
  lin(k, last); return clamp(LA + LB * minutes)
}
# backtest: mean absolute error of one model on one metric (-1 when history is too short)
function backtest(k, model,   e, stride, err, c) {
  stride = int((n - win - bt) / 150) + 1                                   # at most ~150 windows
  for (e = win; e + bt <= n; e += stride) {
    err += abs(predict(model, k, e, T[e + bt] - T[e]) - V[k, e + bt]); c++
  }
  BT_N = c
  return (c >= 5) ? err / c : -1
}
# pick: choose the model for metric k. The best SIMPLE model (ewma or sma) wins unless the trend model
# (linear) beats it by at least 10% - extrapolating 30 minutes ahead is risky, so it must earn its place.
function pick(k,   j) {
  for (j = 1; j <= 3; j++) ME[j] = backtest(k, MODEL[j])                   # ME[1]=ewma ME[2]=sma ME[3]=linear
  PM = "ewma"; PE = ME[1]                                                  # no backtest possible -> safest model
  if (ME[1] >= 0) {
    if (ME[2] >= 0 && ME[2] < ME[1] - 1e-9) { PM = "sma"; PE = ME[2] }
    if (ME[3] >= 0 && ME[3] < PE * 0.9 - 1e-9) { PM = "linear"; PE = ME[3] }
  }
  if (force == "ewma" || force == "sma" || force == "linear")              # BRAIN_MODEL forces one model
    for (j = 1; j <= 3; j++) if (MODEL[j] == force) { PM = force; PE = ME[j] }
}
function jnum(x) { return (x < 0) ? "null" : sprintf("%.2f", x) }

END {
  if (mode == "backtest") {
    printf "%-14s %8s %10s %10s %10s   %s\n", "metric", "windows", "ewma_MAE", "sma_MAE", "linear_MAE", "best"
    for (k = 1; k <= 3; k++) {
      pick(k)
      printf "%-14s %8d %10s %10s %10s   %s\n", NAME[k], BT_N, jnum(ME[1]), jnum(ME[2]), jnum(ME[3]), (PE < 0) ? "(not enough history)" : PM
    }
    printf "points=%d window=%d backtest_steps=%d (MAE = mean absolute error, in percentage points)\n", n, win, bt
    exit
  }
  if (n < minpts) {
    printf "{\"timestamp\":%d,\"points\":%d,\"horizon_min\":%d,\"worried\":false,\"anomaly\":false,\"reason\":\"Learning: %d of %d points collected\",\"metrics\":{}}\n", now, n, horizon, n, minpts
    exit
  }
  thr[1] = cpu_thr; thr[2] = mem_thr; thr[3] = disk_thr
  worried = 0; anomaly = 0; reason = ""; out = ""
  for (k = 1; k <= 3; k++) {
    pick(k); best = PM; bm = PE
    fc = predict(best, k, n, horizon)
    lin(k, n); trend = LB; cur = V[k, n]
    s = 0; q = 0; for (i = 1; i <= n; i++) { s += V[k, i]; q += V[k, i] * V[k, i] }
    mean = s / n; var = q / n - mean * mean; sd = (var > 0) ? sqrt(var) : 0
    z = (sd > 0.001) ? (cur - mean) / sd : 0
    if (abs(z) > zlimit) anomaly = 1
    cross = (k < 3) ? (fc >= thr[k]) : (fc <= thr[k])                       # cpu/mem go up, free disk goes down
    if (cross && !worried) {
      worried = 1
      reason = sprintf("%s forecast %.1f vs limit %s in %d min (model %s)", NAME[k], fc, thr[k], horizon, best)
      if (best == "linear" && trend != 0 && ((thr[k] - cur) / trend) > 0) reason = reason sprintf(", reached in about %d min", (thr[k] - cur) / trend)
    }
    out = out sprintf("%s\"%s\":{\"model\":\"%s\",\"mae\":%s,\"now\":%.1f,\"forecast\":%.1f,\"trend_per_min\":%.3f,\"mean\":%.1f,\"std\":%.2f,\"z\":%.1f}", (k > 1 ? "," : ""), NAME[k], best, jnum(bm), cur, fc, trend, mean, sd, z)
  }
  if (!worried) reason = sprintf("No trouble expected in the next %d minutes", horizon)
  printf "{\"timestamp\":%d,\"points\":%d,\"horizon_min\":%d,\"window\":%d,\"worried\":%s,\"anomaly\":%s,\"reason\":\"%s\",\"metrics\":{%s}}\n", now, n, horizon, win, worried ? "true" : "false", anomaly ? "true" : "false", reason, out
}
