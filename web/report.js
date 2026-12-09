// SysPet report: summary table, minutes per mood and two SVG charts for the LAST HOUR of history.csv.
// "Last hour" is measured from the newest sample, not from the browser clock. Owner: face
'use strict';

const HOUR = 3600;
const METRICS = [
  ['cpu_pct', 'CPU %'], ['mem_pct', 'Memory used %'], ['disk_free_pct', 'Disk free %'],
  ['load1', 'Load (1 min)'], ['temp_c', 'Temperature C'], ['zombies', 'Zombie processes'],
  ['rx_kbps', 'Network in KB/s'], ['tx_kbps', 'Network out KB/s'],
];

function parseCsv(text) {            // first line = header; "NA" stays a string
  const lines = text.trim().split('\n');
  const head = lines[0].split(',');
  return lines.slice(1).map((l) => {
    const cells = l.split(',');
    const row = {};
    head.forEach((h, i) => { row[h] = (h === 'mood' || cells[i] === 'NA') ? cells[i] : Number(cells[i]); });
    return row;
  }).filter((r) => Number.isFinite(r.timestamp));
}

function stats(rows, key) {          // min / average / max over the numeric values
  const v = rows.map((r) => r[key]).filter((x) => typeof x === 'number');
  if (!v.length) return null;
  return { min: Math.min(...v), avg: v.reduce((a, b) => a + b, 0) / v.length, max: Math.max(...v) };
}

function table(el, head, body) {
  el.innerHTML = '<thead><tr>' + head.map((h) => '<th>' + h + '</th>').join('') + '</tr></thead><tbody>' +
    body.map((r) => '<tr>' + r.map((c) => '<td>' + c + '</td>').join('') + '</tr>').join('') + '</tbody>';
}

function moodMinutes(rows) {         // each sample "owns" the time until the next one (capped at 60 s)
  const out = {};
  for (let i = 0; i < rows.length - 1; i++) {
    const dt = Math.min(rows[i + 1].timestamp - rows[i].timestamp, 60);
    out[rows[i].mood] = (out[rows[i].mood] || 0) + dt / 60;
  }
  return out;
}

function chart(el, rows, series) {   // series = [[key, colour, label], ...], y axis fixed to 0..100
  const W = 720, H = 200, L = 36, B = 22, T = 8;
  const t0 = rows[0].timestamp, t1 = rows[rows.length - 1].timestamp || t0 + 1;
  const x = (t) => L + ((t - t0) / Math.max(1, t1 - t0)) * (W - L - 8);
  const y = (v) => T + (1 - v / 100) * (H - T - B);
  const step = Math.max(1, Math.floor(rows.length / 300));           // at most ~300 points per line
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
  svg.setAttribute('class', 'chart');
  svg.setAttribute('role', 'img');
  svg.setAttribute('aria-label', series.map((s) => s[2]).join(' and ') + ' over the last hour');
  let g = '';
  for (const v of [0, 25, 50, 75, 100]) {
    g += '<line x1="' + L + '" x2="' + (W - 8) + '" y1="' + y(v) + '" y2="' + y(v) + '" stroke="#273152"/>' +
         '<text x="2" y="' + (y(v) + 4) + '" font-size="11" fill="#93a1c2">' + v + '</text>';
  }
  g += '<text x="' + L + '" y="' + (H - 6) + '" font-size="11" fill="#93a1c2">' + new Date(t0 * 1000).toLocaleTimeString([], { hour12: false }) + '</text>' +
       '<text x="' + (W - 60) + '" y="' + (H - 6) + '" font-size="11" fill="#93a1c2">' + new Date(t1 * 1000).toLocaleTimeString([], { hour12: false }) + '</text>';
  series.forEach(([key, colour, label], i) => {
    const pts = rows.filter((r, n) => n % step === 0 && typeof r[key] === 'number').map((r) => x(r.timestamp).toFixed(1) + ',' + y(r[key]).toFixed(1));
    g += '<polyline fill="none" stroke="' + colour + '" stroke-width="2" points="' + pts.join(' ') + '"/>' +
         '<text x="' + (L + 8 + i * 140) + '" y="' + (T + 12) + '" font-size="12" fill="' + colour + '">' + label + '</text>';
  });
  svg.innerHTML = g;
  el.appendChild(svg);
}

async function main() {
  const r = await fetch('data/history.csv?t=' + Date.now(), { cache: 'no-store' });
  if (!r.ok) { document.getElementById('period').textContent = 'No history yet (data/history.csv).'; return; }
  const all = parseCsv(await r.text());
  if (all.length < 2) { document.getElementById('period').textContent = 'Not enough history yet.'; return; }
  const end = all[all.length - 1].timestamp;
  const rows = all.filter((x) => x.timestamp > end - HOUR);
  const fmt = (t) => new Date(t * 1000).toLocaleString([], { hour12: false });
  document.getElementById('period').textContent = rows.length + ' samples from ' + fmt(rows[0].timestamp) + ' to ' + fmt(end);

  table(document.getElementById('summary'), ['Metric', 'Min', 'Average', 'Max'],
    METRICS.map(([key, label]) => { const s = stats(rows, key); return s ? [label, s.min.toFixed(1), s.avg.toFixed(1), s.max.toFixed(1)] : [label, 'n/a', 'n/a', 'n/a']; }));
  const mm = moodMinutes(rows);
  table(document.getElementById('moods'), ['Mood', 'Minutes'], Object.entries(mm).sort((a, b) => b[1] - a[1]).map(([m, v]) => [m, v.toFixed(1)]));
  chart(document.getElementById('chart-cpu'), rows, [['cpu_pct', '#ff9f5a', 'CPU %'], ['mem_pct', '#7cc0ff', 'Memory used %']]);
  chart(document.getElementById('chart-disk'), rows, [['disk_free_pct', '#5eead4', 'Disk free %']]);
}
main();
