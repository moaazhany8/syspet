// Jathoum - SysPet face. Plain JavaScript, no framework.
// Reads (same folder layout in nginx and in scripts/serve.sh):
//   data/status.json      written by the collector every INTERVAL seconds
//   data/prediction.json  written by the brain
//   data/alerts.log       one line per mood change:  epoch|old|new|reason
//   config/moods.conf     name|face|sentence|priority  (the same file the collector uses)
// Owner: face
'use strict';

const POLL_MS = 2000;

// The seven moods live in config/moods.conf. These copies keep the page usable
// if the config file cannot be fetched (for example while the collector is down).
const FALLBACK_MOODS = {
  happy:    { face: '\\(^v^)/',   sentence: 'I feel great, nothing is burning!' },
  tired:    { face: '^(-_-)^#',   sentence: 'Ouch, my head is splitting! I need a rest.' },
  hungry:   { face: '^(o~o)^?',   sentence: 'My disk pantry is almost empty.' },
  feverish: { face: '^(>_<)^~',   sentence: 'I feel hot and itchy.' },
  scared:   { face: '^(O_O)^!',   sentence: 'I heard something suspicious!' },
  worried:  { face: '^(_._)^?',   sentence: 'I think trouble is coming soon.' },
  sleeping: { face: '^(-v-)^zZ',  sentence: 'Shh... I am sitting on your chest, napping.' },
  offline:  { face: '(x_x)',      sentence: 'I cannot hear my senses.' },
};

// What to show; max draws the bar, warn starts the red bar, low = warn when the value falls.
const GAUGES = [
  { key: 'cpu_pct', label: 'CPU', unit: '%', max: 100, warn: 85 },
  { key: 'mem_pct', label: 'Memory used', unit: '%', max: 100, warn: 85 },
  { key: 'disk_free_pct', label: 'Disk free', unit: '%', max: 100, warn: 15, low: true },
  { key: 'load1', label: 'Load (1 min)', unit: '', max: 4, warn: 3 },
  { key: 'temp_c', label: 'Temperature', unit: '\u00b0C', max: 100, warn: 75, none: 'no sensor' },
  { key: 'zombies', label: 'Zombie processes', unit: '', max: 10, warn: 5 },
  { key: 'listen_ports', label: 'Listening ports', unit: '', max: 30, warn: 25, none: 'unknown' },
  { key: 'rx_kbps', label: 'Network in', unit: ' KB/s', max: 2000 },
  { key: 'tx_kbps', label: 'Network out', unit: ' KB/s', max: 2000 },
];
const PRETTY_METRIC = { cpu_pct: 'CPU', mem_pct: 'Memory', disk_free_pct: 'Disk free' };
const FACE_ORDER = ['happy', 'tired', 'hungry', 'feverish', 'scared', 'worried', 'sleeping'];
const BEEP_HZ = { happy: 660, tired: 330, hungry: 440, feverish: 880, scared: 990, worried: 520, sleeping: 260, offline: 180 };

let moods = { ...FALLBACK_MOODS };
let lastTimestamp = null;        // timestamp of the newest status.json we saw
let lastChangeAt = Date.now();   // browser time when that timestamp last changed
let lastSampleAt = null;         // newest sample epoch, for the "x ago" line
let shownMood = null;
let soundOn = false;
let audio = null;

// ---------- small helpers ----------
const $ = (id) => document.getElementById(id);

async function fetchText(path) {
  const r = await fetch(path + '?t=' + Date.now(), { cache: 'no-store' });
  if (!r.ok) throw new Error(path + ' ' + r.status);
  return r.text();
}

function parseMoods(text) {   // "name|face|sentence|priority" per line, # = comment
  const out = {};
  for (const line of text.split('\n')) {
    if (!line.trim() || line.startsWith('#')) continue;
    const [name, face, sentence] = line.split('|');
    if (!name || !face) continue;
    out[name.trim()] = { face, sentence: sentence || '' };
  }
  out.offline = FALLBACK_MOODS.offline;
  return out;
}

function label(name) {
  return name ? name.charAt(0).toUpperCase() + name.slice(1) : 'Unknown';
}

function fmtValue(v) {
  const n = Number(v);
  if (!Number.isFinite(n)) return String(v);
  return Number.isInteger(n) ? String(n) : n.toFixed(1);
}

function fmtMetric(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n.toFixed(1) : '-';
}

function clock(epoch) { return new Date(epoch * 1000).toLocaleTimeString([], { hour12: false }); }

function ago(seconds) {
  if (seconds < 90) return Math.round(seconds) + ' s';
  if (seconds < 5400) return Math.round(seconds / 60) + ' min';
  return (seconds / 3600).toFixed(1) + ' h';
}

// ---------- drawing ----------
function drawGauges(s) {
  const box = $('gauges');
  if (!box) return;
  if (!box.dataset.built) {
    for (const g of GAUGES) {
      const el = document.createElement('div');
      el.className = 'gauge';
      el.dataset.key = g.key;

      const row = document.createElement('div');
      row.className = 'row';
      const name = document.createElement('span');
      name.className = 'label';
      name.textContent = g.label;
      const val = document.createElement('span');
      val.className = 'val';
      val.id = 'v-' + g.key;
      row.append(name, val);

      const bar = document.createElement('div');
      bar.className = 'bar';
      const fill = document.createElement('i');
      fill.id = 'b-' + g.key;
      bar.appendChild(fill);

      el.append(row, bar);
      box.appendChild(el);
    }
    box.dataset.built = '1';
  }

  for (const g of GAUGES) {
    const v = s[g.key];
    const missing = v === null || v === undefined;
    const n = Number(v);
    const el = box.querySelector('[data-key="' + g.key + '"]');
    const val = $('v-' + g.key);
    const fill = $('b-' + g.key);
    if (!el || !val || !fill) continue;

    val.textContent = missing ? (g.none || '-') : fmtValue(v) + g.unit;
    fill.style.width = missing || !Number.isFinite(n) ? '0%' : Math.min(100, Math.max(0, (n / g.max) * 100)) + '%';

    const warn = !missing && Number.isFinite(n) && (g.warn !== undefined) &&
      (g.low ? n <= g.warn : n >= g.warn);
    el.classList.toggle('warn', Boolean(warn));
  }
}

function markFace(mood) {
  const chips = document.querySelectorAll('.face-chip');
  for (const chip of chips) {
    chip.setAttribute('aria-current', chip.dataset.mood === mood ? 'true' : 'false');
  }
}

function drawStatus(s, stale) {
  const mood = stale ? 'offline' : (s.mood || 'offline');
  const m = moods[mood] || moods.happy || FALLBACK_MOODS.happy;

  document.body.dataset.mood = mood;
  if ($('face')) $('face').textContent = m.face;
  if ($('mood-name')) $('mood-name').textContent = stale ? 'Offline' : label(mood);
  if ($('sentence')) $('sentence').textContent = stale ? FALLBACK_MOODS.offline.sentence : (m.sentence || '');
  if ($('reason')) {
    $('reason').textContent = stale
      ? 'No new sample for ' + ago((Date.now() - lastChangeAt) / 1000) + '. Is the collector running?'
      : (s.reason || 'Everything is below the warning levels');
  }
  if ($('live-label')) $('live-label').textContent = stale ? 'Offline' : 'Live';
  if ($('dot')) $('dot').classList.toggle('off', Boolean(stale));

  if (!stale && s.timestamp) lastSampleAt = s.timestamp;
  markFace(mood);

  if (mood !== shownMood) {
    if (shownMood !== null) beep(mood);
    shownMood = mood;
  }
}

function drawBrain(p) {
  if ($('brain-reason')) $('brain-reason').textContent = p.reason || 'No prediction yet';
  const list = $('brain-list');
  if (!list) return;
  list.innerHTML = '';

  const entries = Object.entries(p.metrics || {});
  for (const [key, m] of entries) {
    const li = document.createElement('li');

    const name = document.createElement('span');
    name.className = 'name';
    name.textContent = PRETTY_METRIC[key] || key;

    const nums = document.createElement('span');
    nums.className = 'nums';
    nums.textContent = fmtMetric(m.now) + '% \u2192 ' + fmtMetric(m.forecast) + '%';

    const meta = document.createElement('span');
    meta.className = 'meta';

    const model = document.createElement('span');
    model.className = 'pill';
    model.textContent = m.model || 'model';
    meta.appendChild(model);

    const trend = Number(m.trend_per_min);
    if (Number.isFinite(trend)) {
      const dir = Math.abs(trend) < 0.01 ? '\u2192' : (trend > 0 ? '\u2197' : '\u2198');
      const text = document.createElement('span');
      text.textContent = dir + ' ' + Math.abs(trend).toFixed(2) + ' / min';
      meta.appendChild(text);
    }
    if (m.mae !== null && m.mae !== undefined) {
      const mae = document.createElement('span');
      mae.textContent = 'MAE ' + fmtMetric(m.mae);
      meta.appendChild(mae);
    }

    li.append(name, nums, meta);
    list.appendChild(li);
  }

  if (p.anomaly) {
    const li = document.createElement('li');
    const name = document.createElement('span');
    name.className = 'name';
    name.textContent = 'Unusual activity';
    const nums = document.createElement('span');
    nums.className = 'nums';
    nums.textContent = 'z-score';
    const meta = document.createElement('span');
    meta.className = 'meta';
    meta.textContent = 'One metric is far from its normal history.';
    li.append(name, nums, meta);
    list.appendChild(li);
  }
}

function drawAlerts(text) {
  const rows = text.split('\n').filter(Boolean).map((l) => l.split('|')).filter((r) => r.length >= 4);
  const ol = $('alerts');
  if (!ol) return;
  ol.innerHTML = '';

  for (const [t, from, to, why] of rows.slice(-5).reverse()) {
    const li = document.createElement('li');

    const line = document.createElement('div');
    line.className = 'line';
    const time = document.createElement('time');
    time.textContent = clock(Number(t));
    const what = document.createElement('span');
    what.className = 'what';
    what.textContent = label(from) + ' \u2192 ' + label(to);
    line.append(time, what);

    const reason = document.createElement('p');
    reason.className = 'why';
    reason.textContent = why || '';

    li.append(line, reason);
    ol.appendChild(li);
  }

  if (!rows.length) {
    const li = document.createElement('li');
    li.className = 'muted';
    li.textContent = 'No alerts yet';
    ol.appendChild(li);
  }
  if ($('alert-count')) $('alert-count').textContent = String(rows.length);

  // bonus: time since the last fever, from the same log
  const fevers = rows.filter((r) => r[2] === 'feverish');
  if ($('fever')) {
    $('fever').textContent = fevers.length
      ? 'Last fever: ' + ago(Date.now() / 1000 - Number(fevers[fevers.length - 1][0])) + ' ago'
      : 'No fever recorded yet';
  }
}

function drawFaces() {
  const box = $('faces');
  if (!box) return;
  box.innerHTML = '';
  for (const mood of FACE_ORDER) {
    const m = moods[mood];
    if (!m) continue;
    const chip = document.createElement('div');
    chip.className = 'face-chip';
    chip.dataset.mood = mood;
    chip.title = m.sentence || label(mood);

    const face = document.createElement('pre');
    face.textContent = m.face;
    const name = document.createElement('span');
    name.textContent = label(mood);

    chip.append(face, name);
    box.appendChild(chip);
  }
  markFace(document.body.dataset.mood || 'happy');
}

// bonus: the pet greets you according to the time of day
function greeting() {
  const h = new Date().getHours();
  if (h < 5) return 'It is the middle of the night, I am yawning.';
  if (h < 12) return 'Good morning!';
  if (h < 18) return 'Good afternoon!';
  return 'Good evening!';
}

// bonus: a short beep when the mood changes (browsers need a click first, so it starts muted)
function beep(mood) {
  if (!soundOn) return;
  audio = audio || new (window.AudioContext || window.webkitAudioContext)();
  const osc = audio.createOscillator();
  const gain = audio.createGain();
  osc.frequency.value = BEEP_HZ[mood] || 440;
  gain.gain.value = 0.08;
  osc.connect(gain);
  gain.connect(audio.destination);
  osc.start();
  osc.stop(audio.currentTime + 0.25);
}

const soundButton = $('sound');
if (soundButton) {
  soundButton.addEventListener('click', () => {
    soundOn = !soundOn;
    soundButton.setAttribute('aria-pressed', String(soundOn));
    soundButton.textContent = soundOn ? 'Sound on' : 'Sound off';
    if (soundOn) beep('happy');
  });
}

function updateAge() {
  const el = $('updated');
  if (!el) return;
  if (!lastSampleAt) { el.textContent = '\u2013'; return; }
  el.textContent = ago(Math.max(0, Date.now() / 1000 - lastSampleAt)) + ' ago';
}

// ---------- the loop ----------
async function tick() {
  try {
    const status = JSON.parse(await fetchText('data/status.json'));
    if (status.timestamp !== lastTimestamp) {
      lastTimestamp = status.timestamp;
      lastChangeAt = Date.now();
    }
    // stale = the sample did not change for STALE_FACTOR x interval (browser time, so clock drift cannot fool us)
    const interval = Number(status.interval) > 0 ? Number(status.interval) : 5;
    const stale = Date.now() - lastChangeAt > 3 * interval * 1000 + POLL_MS;
    drawStatus(status, stale);
    drawGauges(status);
  } catch (e) {
    drawStatus({}, true);
    if ($('reason')) $('reason').textContent = 'Cannot read data/status.json (' + e.message + ')';
  }

  const [brain, alerts] = await Promise.allSettled([
    fetchText('data/prediction.json').then((t) => JSON.parse(t)),
    fetchText('data/alerts.log'),
  ]);
  if (brain.status === 'fulfilled') drawBrain(brain.value);
  else if ($('brain-reason')) $('brain-reason').textContent = 'No prediction yet';
  if (alerts.status === 'fulfilled') drawAlerts(alerts.value);

  if ($('greeting')) $('greeting').textContent = greeting();
  updateAge();
}

async function start() {
  try {
    moods = parseMoods(await fetchText('config/moods.conf'));
  } catch (e) {
    moods = { ...FALLBACK_MOODS };
  }
  drawFaces();
  await tick();
  setInterval(tick, POLL_MS);
  setInterval(updateAge, 1000);
}

start();
