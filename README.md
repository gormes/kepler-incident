# The Kepler Incident — CTF Terminal

A web-based Linux terminal CTF for learning basic shell commands. Students investigate the mysterious disappearance of the crew of **KEPLER-7**, an orbital research station that went dark on March 14, 2089.

Five flags are hidden across the filesystem, each teaching a core terminal skill: `cat`, `ls -a` / `cd`, absolute path navigation, `find`, and `grep`.

---

## Requirements

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/) (included with Docker Desktop)

---

## Build & Run

```bash
# Clone / download this directory, then:
cd kepler-incident

# Build the image and start the container
docker compose up --build

# Or run in the background
docker compose up --build -d
```

The first build takes ~2–3 minutes (compiling `node-pty` native bindings).

---

## Access

Open your browser and navigate to:

```
http://localhost:3000
```

Students connect directly to this URL. Each browser tab gets its own independent shell session.

To share with students on your local network, replace `localhost` with your machine's local IP address (e.g. `http://192.168.1.42:3000`).

---

## Stop the Container

```bash
docker compose down
```

---

## Resetting / Rebuilding

The CTF filesystem is built into the image. To reset a student's session, they simply **refresh the browser** — each page load creates a fresh shell.

To rebuild the image from scratch (e.g. after modifying challenge content):

```bash
docker compose down
docker compose up --build
```

---

## Flags (spoiler)

See `walkthrough.md` for the complete instructor walkthrough including all flags, exact commands, and teaching notes.

---

## Architecture

| Component | Details |
|-----------|---------|
| Frontend | xterm.js terminal, space-themed CSS, WebSocket client |
| Backend | Node.js + Express, WebSocket server, `node-pty` for real bash PTY |
| Shell | `/bin/bash` running as user `crew` (uid 1000) |
| CTF files | Baked into the Docker image via `ctf-setup/setup.sh` |

```
Browser (xterm.js)  ←─── WebSocket ───→  Node.js server  ───→  bash PTY (crew@kepler-station)
```
