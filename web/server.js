const express = require('express');
const http = require('http');
const WebSocket = require('ws');
const pty = require('node-pty');
const path = require('path');
const { execSync } = require('child_process');

const app = express();
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

app.use(express.static(path.join(__dirname, 'public')));

let crewUid = 1000;
let crewGid = 1000;
try {
  crewUid = parseInt(execSync('id -u crew').toString().trim());
  crewGid = parseInt(execSync('id -g crew').toString().trim());
} catch (_) {}

wss.on('connection', (ws, req) => {
  console.log(`[KEPLER-7] New investigator connected from ${req.socket.remoteAddress}`);

  const shell = pty.spawn('/bin/bash', ['--login'], {
    name: 'xterm-256color',
    cols: 200,
    rows: 50,
    cwd: '/home/crew',
    uid: crewUid,
    gid: crewGid,
    env: {
      HOME: '/home/crew',
      USER: 'crew',
      LOGNAME: 'crew',
      SHELL: '/bin/bash',
      TERM: 'xterm-256color',
      PATH: '/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin',
      LANG: 'en_US.UTF-8',
    },
  });

  shell.on('data', (data) => {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify({ type: 'output', data }));
    }
  });

  ws.on('message', (raw) => {
    try {
      const msg = JSON.parse(raw);
      if (msg.type === 'input') {
        shell.write(msg.data);
      } else if (msg.type === 'resize') {
        shell.resize(Math.max(2, msg.cols), Math.max(2, msg.rows));
      }
    } catch (_) {}
  });

  const cleanup = () => {
    try { shell.kill(); } catch (_) {}
  };

  ws.on('close', cleanup);
  ws.on('error', cleanup);

  shell.on('exit', () => {
    if (ws.readyState === WebSocket.OPEN) {
      ws.close();
    }
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`[KEPLER-7] Investigation terminal active on port ${PORT}`);
});
