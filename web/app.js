// SysPet face: shows the pet's mood live. Plain JavaScript, no framework.
// Reads (same folder layout in nginx and in scripts/serve.sh):
//   data/status.json      written by the collector every INTERVAL seconds
//   data/prediction.json  written by the brain
//   data/alerts.log       one line per mood change:  epoch|old|new|reason
//   config/moods.conf     name|face|sentence|priority  (the same file the collector uses)
// Owner: face
'use strict';

const POLL_MS = 2000;
const FALLBACK_MOODS = {
  happy: { face: '\\(^v^)/', sentence: 'I feel great, nothing is burning!' },
  offline: { face: '(x_x)', sentence: 'I cannot hear my senses.' },
};
const GAUGES = [   // what to show; "max" is only used to draw the bar
  { key: 'cpu_pct', label: 'CPU', unit: '%', max: 100 },
  { key: 'mem_pct', label: 'Memory used', unit: '%', max: 100 },
  { key: 'disk_free_pct', label: 'Disk free', unit: '%', max: 100 },
  { key: 'load1', label: 'Load (1 min)', unit: '', max: 4 },
  { key: 'temp_c', label: 'Temperature', unit: ' C', max: 100, none: 'no sensor' },
  { key: 'zombies', label: 'Zombie processes', unit: '', max: 10 },
  { key: 'listen_ports', label: 'Listening ports', unit: '', max: 30, none: 'unknown' },
  { key: 'rx_kbps', label: 'Network in', unit: ' KB/s', max: 2000 },
  { key: 'tx_kbps', label: 'Network out', unit: ' KB/s', max: 2000 },
];
const BEEP_HZ = { happy: 660, tired: 330, hungry: 440, feverish: 880, scared: 990, worried: 520, sleeping: 260 };

let moods = FALLBACK_MOODS;      // filled from moods.conf
let lastTimestamp = null;        // timestamp of the newest status.json we saw
let lastChangeAt = Date.now();   // browser time when that timestamp last changed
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
    out[name] = { face, sentence };
  }
  out.offline = FALLBACK_MOODS.offline;
  return out;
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
  if (!box.children.length) {   // build the cards once, update them afterwards
    for (const g of GAUGES) {
      const el = document.createElement('div');
      el.className = 'gauge';
      el.innerHTML = '<div class="row"><span>' + g.label + '</span><span class="val" id="v-' + g.key + '"></span></div>' +
                     '<div class="bar"><i id="b-' + g.key + '"></i></div>';
      box.appendChild(el);
    }
  }
  for (const g of GAUGES) {
    const v = s[g.key];
    const missing = v === null || v === undefined;
    $('v-' + g.key).textContent = missing ? (g.none || '-') : v + g.unit;
    $('b-' + g.key).style.width = missing ? '0%' : Math.min(100, (v / g.max) * 100) + '%';
  }
}

function drawStatus(s, stale) {
  const mood = stale ? 'offline' : s.mood;
  const m = moods[mood] || moods.happy || FALLBACK_MOODS.happy;
  document.body.dataset.mood = mood;
  $('face').textContent = m.face;
  $('mood-name').textContent = stale ? 'Not responding' : mood.charAt(0).toUpperCase() + mood.slice(1);
  $('sentence').textContent = m.sentence;
  $('reason').textContent = stale ? 'No new sample for ' + ago((Date.now() - lastChangeAt) / 1000) + '. Is the collector running?' : s.reason;
  if (mood !== shownMood) { if (shownMood !== null) beep(mood); shownMood = mood; }
}

function drawBrain(p) {
  $('brain-reason').textContent = p.reason || '';
  const list = $('brain-list');
  list.innerHTML = '';
  for (const [name, m] of Object.entries(p.metrics || {})) {
    const li = document.createElement('li');
    li.textContent = name + ': now ' + m.now + ' -> in ' + p.horizon_min + ' min ' + m.forecast + '  (model ' + m.model + ', trend ' + m.trend_per_min + '/min)';
    list.appendChild(li);
  }
  if (p.anomaly) { const li = document.createElement('li'); li.textContent = 'Unusual compared with normal history (z-score)'; list.appendChild(li); }
}

function drawAlerts(text) {
  const rows = text.split('\n').filter(Boolean).map((l) => l.split('|'));   // [epoch, old, new, reason]
  const ol = $('alerts');
  ol.innerHTML = '';
  for (const [t, from, to, why] of rows.slice(-5).reverse()) {
    const li = document.createElement('li');
    const time = document.createElement('time');
    time.textContent = clock(Number(t));
    li.append(time, from + ' -> ' + to + ' : ' + why);
    ol.appendChild(li);
  }
  if (!rows.length) ol.innerHTML = '<li class="muted">No alerts yet</li>';
  // bonus: time since the last fever, from the same log
  const fevers = rows.filter((r) => r[2] === 'feverish');
  $('fever').textContent = fevers.length
    ? 'Last fever: ' + ago(Date.now() / 1000 - Number(fevers[fevers.length - 1][0])) + ' ago'
    : 'No fever recorded yet';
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
  osc.connect(gain); gain.connect(audio.destination);
  osc.start(); osc.stop(audio.currentTime + 0.25);
}

$('sound').addEventListener('click', () => {
  soundOn = !soundOn;
  $('sound').setAttribute('aria-pressed', String(soundOn));
  $('sound').textContent = soundOn ? 'Sound on' : 'Sound off';
  if (soundOn) beep('happy');
});

// ---------- the loop ----------
async function tick() {
  try {
    const status = JSON.parse(await fetchText('data/status.json'));
    if (status.timestamp !== lastTimestamp) { lastTimestamp = status.timestamp; lastChangeAt = Date.now(); }
    // stale = the sample did not change for STALE_FACTOR x interval (we compare browser time, so clock drift cannot fool us)
    const stale = Date.now() - lastChangeAt > 3 * status.interval * 1000 + POLL_MS;
    drawStatus(status, stale);
    drawGauges(status);
  } catch (e) {
    drawStatus({}, true);
    $('reason').textContent = 'Cannot read data/status.json (' + e.message + ')';
  }
  try { drawBrain(JSON.parse(await fetchText('data/prediction.json'))); } catch (e) { $('brain-reason').textContent = 'No prediction yet'; }
  try { drawAlerts(await fetchText('data/alerts.log')); } catch (e) { /* no alerts file yet */ }
  $('greeting').textContent = greeting();
}

async function start() {
  try { moods = parseMoods(await fetchText('config/moods.conf')); } catch (e) { /* keep the fallback faces */ }
  await tick();
  setInterval(tick, POLL_MS);
}
start();
