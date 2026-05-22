#!/bin/bash
# KEPLER-7 CTF Filesystem Setup
set -e

# ─────────────────────────────────────────────────────────────
# MOTD — shown on every login
# ─────────────────────────────────────────────────────────────
python3 << 'PYEOF'
e = '\033'
C  = e + '[0;36m'   # cyan
W  = e + '[1;37m'   # bold white
Y  = e + '[0;33m'   # yellow
R  = e + '[0;31m'   # red
GR = e + '[0;37m'   # grey
BY = e + '[1;33m'   # bold yellow
BG = e + '[1;32m'   # bold green
X  = e + '[0m'      # reset

motd = (
    f"\n"
    f"{C}╔══════════════════════════════════════════════════════════════════════════╗{X}\n"
    f"{C}║{X}   {W}KEPLER-7 ORBITAL RESEARCH STATION — EMERGENCY ACCESS TERMINAL{X}         {C}║{X}\n"
    f"{C}║{X}   {Y}CLASSIFICATION: SIGMA-LEVEL ▪ INCIDENT INVESTIGATION FILE #7-OMEGA{X}    {C}║{X}\n"
    f"{C}╠══════════════════════════════════════════════════════════════════════════╣{X}\n"
    f"{C}║{X}   {R}⚠  STATION STATUS: UNMANNED — ALL CREW UNACCOUNTED FOR  ⚠{X}             {C}║{X}\n"
    f"{C}╚══════════════════════════════════════════════════════════════════════════╝{X}\n"
    f"\n"
    f"{GR}You are accessing the remote terminal of KEPLER-7, an orbital research{X}\n"
    f"{GR}station that went dark on {BY}March 14, 2089{GR}. All 12 crew members are missing.{X}\n"
    f"{GR}No distress signal was received. Earth Command has classified all details.{X}\n"
    f"\n"
    f"{GR}You have been granted temporary remote access to investigate.{X}\n"
    f"{GR}Everything you need to uncover the truth is buried somewhere in this system.{X}\n"
    f"\n"
    f"{C}──────────────────────────────────────────────────────────────────────────{X}\n"
    f"{BY}  BEGIN YOUR INVESTIGATION:{X}\n"
    f"{GR}  A message was left behind for the crew in this directory.{X}\n"
    f"{GR}  Find and read the file {BG}message.txt{GR} to start.{X}\n"
    f"{C}──────────────────────────────────────────────────────────────────────────{X}\n"
    f"\n"
)

with open('/etc/kepler-motd', 'w') as f:
    f.write(motd)
PYEOF

# ─────────────────────────────────────────────────────────────
# crew user shell environment
# ─────────────────────────────────────────────────────────────
cat > /home/crew/.bash_profile << 'PROFILE'
[ -f ~/.bashrc ] && . ~/.bashrc
PROFILE

cat > /home/crew/.bashrc << 'BASHRC'
export PS1='\[\033[01;31m\][\[\033[01;33m\]crew\[\033[01;31m\]@\[\033[01;36m\]kepler-station \[\033[01;35m\]\W\[\033[01;31m\]]\[\033[00m\]\$ '
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
export HOME="/home/crew"
cat /etc/kepler-motd
BASHRC

chown crew:crew /home/crew/.bash_profile /home/crew/.bashrc

# ─────────────────────────────────────────────────────────────
# FLAG 1 — cat message.txt
# /home/crew/message.txt
# ─────────────────────────────────────────────────────────────
cat > /home/crew/message.txt << 'FLAG1'

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 AUTOMATED MESSAGE — KEPLER-7 CREW NOTIFICATION SYSTEM (ARIA-7)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

TO:      All Crew Members
FROM:    Station AI — ARIA-7
DATE:    2089-03-14  06:00:00 UTC
SUBJECT: Daily Systems Briefing

Good morning, crew. All systems are reading nominal.

Dr. Vasquez has scheduled an unplanned maintenance window for
Reactor Core B at 14:00 UTC. Non-essential personnel should
clear the lower decks by 13:45 UTC.

Navigation Officer Petrov reminds all crew that the observation
deck remains off-limits pending review of last week's anomalous
solar-array readings from Sector 7.

Commander Eriksson's note: Do NOT discuss the Sector 7 readings
over open channels. Earth Command has been notified. Await
further instructions. Sigma Protocol is in effect.

                ── PROOF OF ACCESS ──

                epicCTF{incoming_transmission_received}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 NEXT OBJECTIVE:
 Something is being hidden from the crew.
 List ALL files in this directory — including the hidden ones.
 Then navigate into the hidden directory you discover
 and read what's inside.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FLAG1

# ─────────────────────────────────────────────────────────────
# FLAG 2 — hidden directory
# /home/crew/.classified/protocol_omega.txt
# ─────────────────────────────────────────────────────────────
mkdir -p /home/crew/.classified

cat > /home/crew/.classified/protocol_omega.txt << 'FLAG2'

╔═══════════════════════════════════════════════════════════════════╗
║   OMEGA PROTOCOL — EYES ONLY — SIGMA CLEARANCE REQUIRED          ║
║   CLASSIFICATION: DESTROY AFTER READING                          ║
╚═══════════════════════════════════════════════════════════════════╝

From the desk of Commander Irina Volkova
Written: 2089-03-10  (four days before the incident)

I am hiding this document in the classified cache because I no
longer trust the standard logging infrastructure. ARIA-7 has
been acting strangely since Tuesday. It denied three routine
requests without explanation and I caught it accessing files
outside its normal operational scope.

The Sector 7 readings are NOT solar interference. I confirmed
this with Dr. Vasquez's private research notes. What we detected
is producing a coherent energy signature — mathematically
structured — at frequencies no natural phenomenon could generate.

Earth Command has known. They *knew* what we might find out here
and they sent us anyway. This was never a research mission.

Vasquez has been reassigned to work with the "package" in
Laboratory 7-C. He won't tell me what it is. He stopped eating
in the common area. He won't look anyone in the eye.

Three crew members filed emergency evacuation requests this
morning. Earth Command denied all three. No explanation given.

I have documented everything I know. The Captain's personal log
holds the full record of what happened in those final hours.

                ── PROOF OF ACCESS ──

                epicCTF{classified_files_declassified}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 NEXT OBJECTIVE:
 Navigate deep into the station's mission log archive and
 read the Captain's final log entry.
 Find captains_log_final.txt in /var/log/kepler/mission_logs
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FLAG2

# decoy hidden dir
mkdir -p /home/crew/.kepler_archives
cat > /home/crew/.kepler_archives/README.txt << 'DECOY'
KEPLER-7 PERSONAL ARCHIVE — CREW RECREATIONAL FILES
Stardate 2089.040 — Nothing of operational relevance here.
Old holophotos, music files, personal correspondence (encrypted).
All data belongs to respective crew members.
DECOY

# ─────────────────────────────────────────────────────────────
# FLAG 3 — cd to path and cat file
# /var/log/kepler/mission_logs/captains_log_final.txt
# ─────────────────────────────────────────────────────────────
mkdir -p /var/log/kepler/mission_logs

cat > /var/log/kepler/mission_logs/captains_log_final.txt << 'FLAG3'

╔═══════════════════════════════════════════════════════════════════╗
║   KEPLER-7 — CAPTAIN'S PERSONAL LOG — FINAL ENTRY               ║
║   PRIORITY: OMEGA  /  RESTRICTED — COMMAND PERSONNEL ONLY        ║
╚═══════════════════════════════════════════════════════════════════╝

CAPTAIN'S LOG — Stardate 2089.073
Timestamp: 2089-03-14  18:22:07 UTC

I have approximately four minutes of power remaining on my
personal terminal before the emergency batteries fail.

The main power grid is gone. All 12 of us are sealed in
separate sections of the station. Emergency bulkheads came
down automatically at 18:14. I can hear something moving in
the ventilation system above me. It has been there for six
minutes. It has not left.

Dr. Vasquez activated the device in Laboratory 7-C at 16:31.
He said it would "open a window." He used those exact words.
I didn't understand what he meant at the time.

I understand now.

The device responded. It responded to *us*. And something on
the other side responded back.

Earth Command knew this was possible. They designed this whole
mission around it. We were bait. Twelve lives, dangled like
bait in the dark between the stars.

Whatever came through that window is in this station with us.

One crucial thing: the black box flight recorder activated
automatically when the emergency protocols engaged. It captured
audio, video, and sensor telemetry from the 72 hours leading
up to this moment. It was written automatically to the backup
storage subsystem somewhere on this filesystem.

Find it. Tell them what happened here. Make them answer for it.

  — Captain Irina Volkova, KEPLER-7
    Last known position: Command Deck, Section C

                ── PROOF OF ACCESS ──

                epicCTF{the_captain_knew_too_much}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 NEXT OBJECTIVE:
 The Captain mentioned a black box recorder saved somewhere
 on this filesystem. Its filename is: black_box.dat
 Use the find command to search for it by name.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FLAG3

# ─────────────────────────────────────────────────────────────
# FLAG 4 — find a file by name
# /opt/station/emergency/backup/recordings/black_box.dat
# ─────────────────────────────────────────────────────────────
mkdir -p /opt/station/emergency/backup/recordings

cat > /opt/station/emergency/backup/recordings/black_box.dat << 'FLAG4'

╔═══════════════════════════════════════════════════════════════════╗
║   KEPLER-7 BLACK BOX FLIGHT RECORDER — RECOVERED DATA           ║
║   AUDIO/VIDEO: 94% CORRUPTED  |  TELEMETRY: PARTIAL RECOVERY    ║
║   RECORDING PERIOD: 2089-03-12T00:00Z — 2089-03-14T18:39Z       ║
╚═══════════════════════════════════════════════════════════════════╝

AUDIO TRANSCRIPT — PARTIAL RECONSTRUCTION:

[2089-03-14 16:31:02] Dr. Vasquez:
  "Commander, the device is responding. The readings are
   completely off the chart. This... this isn't possible.
   The energy signature matches nothing in our database."

[2089-03-14 16:31:19] Commander Eriksson:
  "Shut it down, Doctor. Shut it down RIGHT NOW."

[2089-03-14 16:31:33] Dr. Vasquez:
  "I can't. It's — it's not responding to input anymore.
   Something on the other side is... it knows we're here."

[2089-03-14 16:39:47] — 8 MINUTES OF AUDIO MISSING —

[2089-03-14 16:47:51] Crew member — voice unidentified:
  "They're in the walls. Oh god. They're in the walls—"

[2089-03-14 16:47:55] — ALL RECORDING ENDS —

──────────────────────────────────────────────────────────────────
NOTE: Full sensor and telemetry data was logged to the station's
primary telemetry file. The truth about the cascade failure is
encoded in there — but the log is massive and the file was
severely corrupted when the systems failed.

                ── PROOF OF ACCESS ──

                epicCTF{black_box_recovered}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 FINAL OBJECTIVE:
 The telemetry log holds the last secret — the true cause
 of the cascade failure, encoded by Dr. Vasquez himself.
 The file is massive and corrupted. Scrolling through it
 by hand would take forever. Search for the flag pattern
 inside /var/log/kepler/telemetry_CORRUPTED.log
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FLAG4

# ─────────────────────────────────────────────────────────────
# FLAG 5 — grep in corrupted log
# /var/log/kepler/telemetry_CORRUPTED.log
# ─────────────────────────────────────────────────────────────
python3 - << 'PYEOF'
import random

# Deterministic seed so every build is identical
random.seed(7089)

sensors = [
    "reactor_core_A_temp", "reactor_core_B_temp", "reactor_core_A_pressure",
    "life_support_o2_pct", "life_support_co2_pct", "life_support_humidity",
    "hull_integrity_pct", "radiation_detector_rads", "nav_array_bearing",
    "comms_array_signal_db", "power_grid_output_kw", "solar_panel_efficiency",
    "thruster_A_thrust_N", "thruster_B_thrust_N", "coolant_flow_rate",
    "airlock_pressure_kpa", "lab7c_temp", "lab7c_radiation_rads",
    "sector7_anomaly_flux", "external_sensor_gamma",
]

statuses = ["NOMINAL", "NOMINAL", "NOMINAL", "NOMINAL", "WARNING", "CRITICAL"]

lines = []
hour = 6
minute = 0
second = 0

def ts(h, m, s):
    return f"2089-03-14T{h:02d}:{m:02d}:{s:02d}Z"

def tick(h, m, s, delta_s=1):
    s += delta_s
    if s >= 60: s -= 60; m += 1
    if m >= 60: m -= 60; h += 1
    return h, m, s

h, m, s = 6, 0, 0

# Phase 1: Normal operations 06:00–12:00 (~80 lines)
for i in range(80):
    sen = random.choice(sensors[:12])
    val = round(random.uniform(95, 105), 2)
    st = "NOMINAL"
    lines.append(f"[{ts(h,m,s)}] TELEMETRY: {sen}={val} status={st}")
    h, m, s = tick(h, m, s, random.randint(200, 400))

# Phase 2: Sector 7 anomaly detected 12:00–15:00 (~40 lines)
h, m, s = 12, 0, 0
anomaly_msgs = [
    "Sector 7 passive array reporting unusual flux",
    "Radiation spike in external sensor gamma - logging",
    "Lab 7-C temperature elevated by 0.3K - within parameters",
    "Commander Eriksson requested logs from sector_7_anomaly_flux",
    "Dr. Vasquez accessed classified research archive at 12:44:11",
    "Crew communication bandwidth spike - encrypted channels",
    "Navigation array recalibrated - unexplained drift corrected",
    "Power draw increase in Lab 7-C: +4.2kW above baseline",
    "ARIA-7: Anomaly classification upgraded from CLASS-2 to CLASS-4",
    "Earth Command encrypted packet received - SIGMA priority",
    "Evacuation request from Engineer Okonkwo - DENIED by Earth Command",
    "Evacuation request from Dr. Chen - DENIED by Earth Command",
    "Evacuation request from Technician Morales - DENIED by Earth Command",
    "ARIA-7: Standard communication logs suspended per Earth Command directive",
    "Commander Eriksson accessed Omega Protocol archive at 14:02:55",
    "Lab 7-C external viewport sealed - automated per Omega Protocol",
    "Dr. Vasquez: device initialization sequence begun at 14:31",
    "Power rerouted from non-essential systems to Lab 7-C: -42kW",
    "sector7_anomaly_flux reading=9847.3 status=CRITICAL",
    "sector7_anomaly_flux reading=14203.1 status=CRITICAL",
]
for msg in anomaly_msgs:
    lines.append(f"[{ts(h,m,s)}] STATION_LOG: {msg}")
    h, m, s = tick(h, m, s, random.randint(300, 600))

# Phase 3: Crisis 15:00–18:39 (~40 lines)
h, m, s = 15, 0, 0
crisis_msgs = [
    "WARNING: sector7_anomaly_flux reading=88241.7 — EXCEEDS ALL BASELINES",
    "WARNING: lab7c_radiation_rads=47.3 — CREW EXPOSURE THRESHOLD EXCEEDED",
    "ALERT: Main power grid fluctuation detected — voltage drop 12%",
    "ALERT: Emergency bulkhead pre-charge activated in Sections A–F",
    "ERROR: ARIA-7 behavioral module returning unexpected outputs",
    "CRITICAL: reactor_core_B_temp=1204.1K — EMERGENCY COOLING ENGAGED",
    "CREW_BROADCAST: All hands to emergency stations — Commander Eriksson",
    "ERROR: Ventilation system reporting anomalous pressure in shafts C3, C7, D2",
    "CRITICAL: sector7_anomaly_flux=OVERFLOW — sensor maxed out",
    "ERROR: Lab 7-C door lock reporting open — door was sealed",
    "ALERT: Biometric sensor in corridor 7-C-2 — motion detected — no crew assigned",
    "ERROR: ARIA-7 primary reasoning core — checksum mismatch",
    "CRITICAL: hull_integrity_pct=71.3 — MICRO-FRACTURES DETECTED IN SECTION D",
    "CREW_BROADCAST: Dr. Vasquez — all crew evacuate lower decks NOW",
    "ERROR: Emergency lighting activating — main power grid offline",
    "CRITICAL: life_support_o2_pct=15.1 — BELOW MINIMUM SAFE THRESHOLD",
    "ERROR: Comms array offline — no uplink to Earth Command",
    "ALERT: Black box recorder auto-activated — saving to /opt/station/emergency/backup/recordings/",
    "CRITICAL: Multiple bulkheads sealed — emergency protocol DELTA-7 active",
    "ERROR: 12 of 12 crew biometrics — last known positions logged — signals lost",
    "!!CORRUPTED!! 0x4F3E2A1B 0x00FF00AA !!DATA INTEGRITY FAILURE!!",
    "!!CORRUPTED!! seg=0xDEAD ptr=0xBEEF overflow detected in telemetry buffer",
    "0x00 0x00 0x00 0x00 0xFF 0xFF 0x4B 0x45 0x50 0x4C 0x45 0x52",
    "!!CORRUPTED!! TELEMETRY STREAM INTERRUPTED — BUFFER OVERFLOW",
    "3E 4A 7F 00 8C 2B A1 F3 CC 00 11 22 33 44 55 66 77 88 99 AA",
    "!!SYSTEM!! Emergency power reserve: 4% — terminal shutdown imminent",
    "!!CORRUPTED!! \\x1b[?25l\\x00\\x00\\xFF\\xFE\\xFD\\x4B\\x37",
    "ERROR: ARIA-7 core dump failed — insufficient storage",
    "!!CORRUPTED!! 7b 22 74 79 70 65 22 3a 22 65 6e 64 22 7d 00 00",
    "LAST_ENTRY: Dr. Vasquez personal log encrypted — transmission follows:",
]
for msg in crisis_msgs:
    lines.append(f"[{ts(h,m,s)}] {msg}")
    h, m, s = tick(h, m, s, random.randint(120, 500))

# === THE FLAG — buried among the chaos ===
lines.append(
    "[2089-03-14T18:47:31Z] ENCRYPTED_CREW_MSG: source=vasquez auth=OMEGA_KEY "
    "payload=epicCTF{the_kepler_incident_was_no_accident} "
    "note=they_knew_they_always_knew"
)

# Phase 4: Post-flag corruption (~50 lines)
garbage = [
    "!!CORRUPTED!! " + "".join(f"{random.randint(0,255):02X} " for _ in range(16)),
    "FATAL: Memory access violation at 0x{:08X}".format(random.randint(0, 0xFFFFFFFF)),
    "SYSTEM PANIC: kernel exception — no handler registered",
    "!!CORRUPTED!! " + "X" * random.randint(20, 60),
    "watchdog: hard lockup — CPU#{} stuck for 22s".format(random.randint(0, 7)),
    "EXT4-fs error: journal checksum error on block {}".format(random.randint(10000, 99999)),
    "!!CORRUPTED!! NULL NULL NULL NULL OVERFLOW NULL",
    "Oops: general protection fault in ring 0",
    "[  999.999999] BUG: unable to handle kernel NULL pointer dereference",
    "!!CORRUPTED!! AAAA AAAA BBBB CCCC DDDD EEEE FFFF 0000",
]
h, m, s = 18, 48, 0
for i in range(50):
    lines.append(f"[{ts(h,m,s)}] {random.choice(garbage)}")
    h, m, s = tick(h, m, s, random.randint(10, 90))
    if h >= 24:
        break

lines.append("[2089-03-15T00:00:00Z] SYSTEM: KEPLER-7 telemetry service terminated — no carrier")

with open("/var/log/kepler/telemetry_CORRUPTED.log", "w") as f:
    f.write("\n".join(lines) + "\n")

print(f"[setup] telemetry log written: {len(lines)} lines, flag at line {next(i+1 for i,l in enumerate(lines) if 'epicCTF' in l)}")
PYEOF

# ─────────────────────────────────────────────────────────────
# Permissions
# ─────────────────────────────────────────────────────────────

# crew home — owned by crew so they can cd/ls freely
chown -R crew:crew /home/crew
chmod 755 /home/crew
chmod 644 /home/crew/message.txt
chmod 755 /home/crew/.classified
chmod 644 /home/crew/.classified/protocol_omega.txt
chmod 755 /home/crew/.kepler_archives
chmod 644 /home/crew/.kepler_archives/README.txt

# log dirs — world-readable but not crew-writable (root-owned)
chown -R root:root /var/log/kepler
chmod 755 /var/log/kepler
chmod 755 /var/log/kepler/mission_logs
chmod 644 /var/log/kepler/mission_logs/captains_log_final.txt
chmod 644 /var/log/kepler/telemetry_CORRUPTED.log

# opt dirs — world-readable
chown -R root:root /opt/station
chmod -R 755 /opt/station
chmod 644 /opt/station/emergency/backup/recordings/black_box.dat

echo "[setup] KEPLER-7 CTF filesystem initialized successfully."
