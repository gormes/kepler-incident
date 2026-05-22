# The Kepler Incident — CTF Walkthrough

> **For instructors/administrators only.** Do not distribute to students.

---

## Overview

Students connect to a web-based Linux terminal simulating the emergency access terminal of **KEPLER-7**, an orbital research station that went dark on March 14, 2089. Five flags are hidden across the filesystem, each teaching a core terminal command. Each flag contains the instructions for finding the next one.

All flags use the format `epicCTF{...}`.

---

## Challenge 1 — `cat`: Read a file

**Skill taught:** Reading file contents with `cat`

**Location:** `/home/crew/message.txt` (the starting directory)

**How to find it:**

The MOTD (shown on login) instructs students to read `message.txt`.

```bash
cat message.txt
```

**Flag:** `epicCTF{incoming_transmission_received}`

**What it teaches:** The `cat` command reads and prints file contents to the terminal. The file is right in front of them in the home directory.

---

## Challenge 2 — `ls -a` + `cd`: Hidden directories

**Skill taught:** Listing hidden files with `ls -a`, navigating with `cd`

**Location:** `/home/crew/.classified/protocol_omega.txt`

**How to find it:**

Flag 1 instructs students to look for hidden files using `ls -a` or `ls -la`.

```bash
ls -la
# Students see .classified/ alongside .kepler_archives/ (decoy)
cd .classified
cat protocol_omega.txt
```

The decoy `.kepler_archives/` directory contains a red-herring README but no flag, nudging students to check both hidden directories.

**Flag:** `epicCTF{classified_files_declassified}`

**What it teaches:** Files and directories starting with `.` are hidden from a plain `ls`. The `-a` flag reveals them. `cd` navigates into directories.

---

## Challenge 3 — `cd` + `cat`: Navigate to an absolute path

**Skill taught:** Navigating to a specific absolute path, reading a file there

**Location:** `/var/log/kepler/mission_logs/captains_log_final.txt`

**How to find it:**

Flag 2 gives the exact directory and filename.

```bash
cd /var/log/kepler/mission_logs
cat captains_log_final.txt
```

Or in one command:

```bash
cat /var/log/kepler/mission_logs/captains_log_final.txt
```

**Flag:** `epicCTF{the_captain_knew_too_much}`

**What it teaches:** The filesystem is a tree. Absolute paths (starting with `/`) work from anywhere. `cd` can take you anywhere on the system.

---

## Challenge 4 — `find`: Locate a file by name

**Skill taught:** Using `find` to search the filesystem for a file by name

**Location:** `/opt/station/emergency/backup/recordings/black_box.dat`

**How to find it:**

Flag 3 tells students the filename (`black_box.dat`) and instructs them to use `find`.

```bash
find / -name "black_box.dat" 2>/dev/null
```

The `2>/dev/null` suppresses permission-denied errors on system directories. Students will see:

```
/opt/station/emergency/backup/recordings/black_box.dat
```

Then:

```bash
cat /opt/station/emergency/backup/recordings/black_box.dat
```

**Flag:** `epicCTF{black_box_recovered}`

**What it teaches:** `find / -name "filename"` searches the entire filesystem tree recursively. `2>/dev/null` redirects stderr, a useful real-world trick.

---

## Challenge 5 — `grep`: Search inside a large file

**Skill taught:** Using `grep` to find a specific line in a large/messy file

**Location:** `/var/log/kepler/telemetry_CORRUPTED.log` (~200 lines, flag at line ~152)

**How to find it:**

Flag 4 gives the exact filename and instructs students to use `grep`.

```bash
grep "epicCTF" /var/log/kepler/telemetry_CORRUPTED.log
```

Output:

```
[2089-03-14T18:47:31Z] ENCRYPTED_CREW_MSG: source=vasquez auth=OMEGA_KEY payload=epicCTF{the_kepler_incident_was_no_accident} note=they_knew_they_always_knew
```

**Flag:** `epicCTF{the_kepler_incident_was_no_accident}`

**What it teaches:** `grep` searches for a pattern in a file and prints matching lines. Essential for log analysis. Without `grep`, students would have to scroll through ~200 lines of corrupted garbage data.

---

## All Flags (Summary)

| # | Command | Flag |
|---|---------|------|
| 1 | `cat message.txt` | `epicCTF{incoming_transmission_received}` |
| 2 | `ls -a`, `cd .classified`, `cat protocol_omega.txt` | `epicCTF{classified_files_declassified}` |
| 3 | `cd /var/log/kepler/mission_logs`, `cat captains_log_final.txt` | `epicCTF{the_captain_knew_too_much}` |
| 4 | `find / -name "black_box.dat" 2>/dev/null` | `epicCTF{black_box_recovered}` |
| 5 | `grep "epicCTF" /var/log/kepler/telemetry_CORRUPTED.log` | `epicCTF{the_kepler_incident_was_no_accident}` |

---

## Filesystem Map

```
/home/crew/                          ← starting directory
├── message.txt                      ← FLAG 1
├── .classified/                     ← hidden (ls -a to see)
│   └── protocol_omega.txt           ← FLAG 2
└── .kepler_archives/                ← decoy hidden dir
    └── README.txt

/var/log/kepler/
├── mission_logs/
│   └── captains_log_final.txt       ← FLAG 3
└── telemetry_CORRUPTED.log          ← FLAG 5

/opt/station/emergency/backup/recordings/
└── black_box.dat                    ← FLAG 4
```

---

## Instructor Notes

- Each connection spawns a **fresh bash shell** as user `crew`. Sessions are fully isolated by PTY.
- The crew user has read-only access to flag files (owned by root, mode 644). Students cannot modify or delete flags.
- Multiple students can connect simultaneously — each gets their own shell session.
- The telemetry log is generated deterministically (seeded random) so it is always identical across builds.
- The decoy `.kepler_archives/` directory is intentional — it teaches students to look at all hidden items, not just stop at the first one.
