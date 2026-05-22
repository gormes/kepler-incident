/* ── KEPLER-7 Investigation Terminal Client ─────────────────── */

/* ── Flag definitions ──────────────────────────────────────── */
const CHALLENGES = [
  { num: 1, flag: 'epicCTF{incoming_transmission_received}',    name: 'Incoming Transmission'  },
  { num: 2, flag: 'epicCTF{classified_files_declassified}',     name: 'Classified Files'       },
  { num: 3, flag: 'epicCTF{the_captain_knew_too_much}',         name: "Captain's Final Log"    },
  { num: 4, flag: 'epicCTF{black_box_recovered}',               name: 'Black Box Recovered'    },
  { num: 5, flag: 'epicCTF{the_kepler_incident_was_no_accident}', name: 'Telemetry Intercept'  },
];

const FLAG_MAP = Object.fromEntries(CHALLENGES.map(c => [c.flag, c]));

/* ── Persistent progress (survives refresh) ────────────────── */
let completed = new Set(JSON.parse(localStorage.getItem('kepler-completed') || '[]'));

function saveProgress() {
  localStorage.setItem('kepler-completed', JSON.stringify([...completed]));
}

/* ── Challenge panel UI ────────────────────────────────────── */
function updatePanel() {
  CHALLENGES.forEach(c => {
    const row    = document.getElementById(`challenge-${c.num}`);
    const status = row.querySelector('.ch-status');
    const done   = completed.has(c.flag);
    row.classList.toggle('completed', done);
    status.textContent = done ? '✓' : '○';
  });

  const count = completed.size;
  const pct   = Math.round((count / CHALLENGES.length) * 100);
  document.getElementById('progress-fill').style.width = `${pct}%`;
  document.getElementById('progress-text').textContent = `${count} / ${CHALLENGES.length}`;

  if (count === CHALLENGES.length) {
    document.getElementById('completion-banner').style.display = 'block';
  }
}

/* ── Toast notifications ───────────────────────────────────── */
function showToast(type, title, sub) {
  const icons = { success: '✓', error: '✗', info: '◈' };
  const toast = document.createElement('div');
  toast.className = `toast toast-${type}`;
  toast.innerHTML = `
    <div class="toast-icon">${icons[type] || '◈'}</div>
    <div class="toast-body">
      <div class="toast-title">${title}</div>
      <div class="toast-sub">${sub}</div>
    </div>
  `;
  document.body.appendChild(toast);

  requestAnimationFrame(() => {
    requestAnimationFrame(() => toast.classList.add('toast-show'));
  });

  setTimeout(() => {
    toast.classList.remove('toast-show');
    toast.classList.add('toast-hide');
    setTimeout(() => toast.remove(), 350);
  }, 3200);
}

/* ── Flag submission ───────────────────────────────────────── */
function submitFlag() {
  const input     = document.getElementById('flag-input');
  const flag      = input.value.trim();
  const challenge = FLAG_MAP[flag];

  if (!flag) return;

  if (!challenge) {
    showToast('error', 'INVALID FLAG', 'ACCESS DENIED — CHECK YOUR INPUT AND TRY AGAIN');
    input.classList.add('input-error');
    setTimeout(() => input.classList.remove('input-error'), 600);
    return;
  }

  if (completed.has(flag)) {
    showToast('info', 'ALREADY CAPTURED', `CHALLENGE ${challenge.num} WAS PREVIOUSLY LOGGED`);
    input.value = '';
    return;
  }

  completed.add(flag);
  saveProgress();
  updatePanel();
  showToast('success', 'FLAG ACCEPTED', `CHALLENGE ${challenge.num}: ${challenge.name.toUpperCase()}`);
  input.value = '';
}

document.getElementById('submit-btn').addEventListener('click', submitFlag);
document.getElementById('flag-input').addEventListener('keydown', e => {
  if (e.key === 'Enter') submitFlag();
});

updatePanel();

/* ── xterm.js Terminal ─────────────────────────────────────── */
const term = new Terminal({
  cursorBlink: true,
  cursorStyle: 'block',
  fontFamily: '"Courier New", Courier, "Lucida Console", monospace',
  fontSize: 14,
  lineHeight: 1.25,
  scrollback: 5000,
  theme: {
    background:    '#04060f',
    foreground:    '#00cc88',
    cursor:        '#00ffaa',
    cursorAccent:  '#04060f',
    selection:     'rgba(0, 204, 136, 0.25)',
    black:         '#0d1528',
    red:           '#ff4455',
    green:         '#00cc88',
    yellow:        '#ffcc00',
    blue:          '#4499ff',
    magenta:       '#cc44ff',
    cyan:          '#00ccee',
    white:         '#c0d0e0',
    brightBlack:   '#2a3a55',
    brightRed:     '#ff6677',
    brightGreen:   '#00ffaa',
    brightYellow:  '#ffdd44',
    brightBlue:    '#66bbff',
    brightMagenta: '#dd77ff',
    brightCyan:    '#44ddff',
    brightWhite:   '#e0f0ff',
  },
});

const fitAddon = new FitAddon.FitAddon();
term.loadAddon(fitAddon);

const termEl = document.getElementById('terminal');
term.open(termEl);
fitAddon.fit();

/* ── WebSocket connection ──────────────────────────────────── */
const connStatus = document.getElementById('conn-status');

function setConnStatus(text, cls) {
  connStatus.textContent = text;
  connStatus.className   = 'status-value ' + (cls || '');
}

function connect() {
  const proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
  const ws    = new WebSocket(`${proto}//${location.host}`);

  ws.addEventListener('open', () => {
    setConnStatus('CONNECTED', 'connected');
    ws.send(JSON.stringify({ type: 'resize', cols: term.cols, rows: term.rows }));
  });

  ws.addEventListener('message', (e) => {
    try {
      const msg = JSON.parse(e.data);
      if (msg.type === 'output') term.write(msg.data);
    } catch (_) {}
  });

  ws.addEventListener('close', () => {
    setConnStatus('DISCONNECTED', 'disconnected');
    term.write('\r\n\r\n\x1b[31m[CONNECTION LOST — KEPLER-7 TERMINAL OFFLINE]\x1b[0m\r\n');
    setTimeout(connect, 3000);
  });

  ws.addEventListener('error', () => setConnStatus('ERROR', 'disconnected'));

  term.onData((data) => {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify({ type: 'input', data }));
    }
  });

  term.onResize((size) => {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify({ type: 'resize', cols: size.cols, rows: size.rows }));
    }
  });
}

connect();

/* ── Resize handling ───────────────────────────────────────── */
new ResizeObserver(() => fitAddon.fit()).observe(termEl);
window.addEventListener('resize', () => fitAddon.fit());

/* ── Focus terminal on click (but not on panel) ────────────── */
document.getElementById('terminal-frame').addEventListener('click', () => term.focus());
term.focus();
