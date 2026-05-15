<p align = "center">
<img  style = "border 20px" src="https://github.com/upasanatailor/DevOps_Projects/blob/main/Images/logo2.png" alt="Upasana tailor github banner" width="100%"/>
<p/>

 <h1>DevOps Projects</h1>

  <p>Daily hands-on Terraform + AWS projects — from zero to certified, one day at a time.</p>

  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" alt="AWS"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/badge/HashiCorp-000000?style=for-the-badge&logo=hashicorp&logoColor=white" alt="HashiCorp"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge" alt="License: MIT"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/github/stars/upasanatailor/AWS_Terraform_Projects?style=for-the-badge&color=gold" alt="GitHub Stars"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/github/forks/upasanatailor/AWS_Terraform_Projects?style=for-the-badge&color=blue" alt="GitHub Forks"/>
  </a>
  <a href="https://github.com/upasanatailor/AWS_Terraform_Projects">
    <img src="https://img.shields.io/github/last-commit/upasanatailor/AWS_Terraform_Projects?style=for-the-badge&color=green" alt="Last Commit"/>
  </a>
</div>

# Day 1 — Linux Filesystem & Permissions



---

## The Problem

A server has been running for months. Nobody knows what's on it. Disk is at 94% and the on-call alert fired at 3am. Your job: SSH in, find what's eating disk space, identify old log files, and produce a report — without breaking anything. You have no GUI, no documentation, just a terminal.

This is a real scenario that happens in every DevOps job.

---

## What We Are Doing

Set up an EC2 lab machine, explore the Linux filesystem, learn to find files by name/age/size, master file permissions, then write a real bash script that generates a log report — exactly what you'd run in the 3am scenario above.

## Why This Matters

Every server, container, and Kubernetes pod runs Linux. When a pod crashes you exec into it blind. When a pipeline fails you SSH into the runner and dig through `/var/log`. When Terraform provisions a machine the first thing it runs is a bash script. No Linux = no DevOps.

---

## What You Can Do After Today

- Navigate any Linux server confidently
- Find files by name, age, or size instantly
- Read and set file permissions correctly
- Write a working bash automation script
- Diagnose disk space issues on a live server
- Answer 12 interview questions confidently
- First GitHub portfolio commit done ✓

---

## Today's Plan

| # | Topic | Time |
|---|-------|------|
| 1 | Filesystem structure — `/etc`, `/var`, `/proc`, `/tmp`, `/usr` | 20 min |
| 2 | Finding files with `find` | 20 min |
| 3 | File permissions — `chmod`, `chown` | 25 min |
| 4 | Mini project — `log_report.sh` | 35 min |
| 5 | Verify + push to GitHub | 10 min |

---

## Setup — Spin Up Your Lab Machine

Use Terraform (your daily project) to provision the lab EC2:

```hcl
resource "aws_instance" "devops_lab" {
  ami           = "ami-0c02fb55956c7d316" # Ubuntu 22.04 us-east-1
  instance_type = "t2.micro"

  tags = {
    Name = "devops-lab"
  }
}
```

SSH in:

```bash
ssh -i your-key.pem ubuntu@<EC2_PUBLIC_IP>
```

---

## Part 1 — Filesystem Structure (20 min)

Run every command below. Don't just read — type them.

```bash
ls /          # see the whole tree
```

| Directory | What lives there |
|-----------|-----------------|
| `/etc` | All config files (nginx.conf, ssh config, etc.) |
| `/var/log` | All log files — you'll live here as DevOps |
| `/usr/bin` | Installed binaries (nginx, python, etc.) |
| `/home` | User home directories |
| `/tmp` | Temporary files, cleared on reboot |
| `/proc` | Live kernel & process info (not real files!) |

```bash
# Navigate and explore
cd /etc && ls -la
cd /var/log && ls -lhS       # sorted by size, human-readable
cat /etc/os-release          # what OS is this?
cat /proc/cpuinfo            # CPU info
cat /proc/meminfo            # memory info
df -h                        # disk usage on all filesystems
du -sh /var/log/*            # what's eating space in /var/log?
```

---

## Part 2 — Finding Files (20 min)

```bash
# find syntax: find <where> <what>
find /etc -name "*.conf"                     # all config files
find /var/log -name "*.log" -mtime -1        # logs modified in last 24h
find /tmp -type f -size +1M                  # files bigger than 1MB
find / -name "passwd" 2>/dev/null            # suppress "permission denied" noise
find /var/log -name "*.log" -mtime +7        # logs older than 7 days ← key for today
```

> **The `2>/dev/null` trick** — `2>` redirects stderr, `/dev/null` is the trash bin.
> You'll use this constantly. It hides "Permission denied" noise from find output.

---

## Part 3 — File Permissions (25 min)

```bash
# Create a test file and inspect its permissions
touch testfile
ls -la testfile
# output: -rw-r--r-- 1 ubuntu ubuntu 0 May 12 10:00 testfile
```

Read permissions left to right:

```
- rw- r-- r--
│  │   │   └── others: read only
│  │   └─────── group:  read only
│  └─────────── owner:  read + write
└────────────── type: (-) file  (d) directory  (l) symlink
```

### Octal numbers you must memorize

| Command | Meaning | Use case |
|---------|---------|----------|
| `chmod 755 file` | rwxr-xr-x | Scripts, directories |
| `chmod 644 file` | rw-r--r-- | Regular files, configs |
| `chmod 600 file` | rw------- | SSH keys, secrets |
| `chmod +x file` | Add execute for all | Quick script execution |

```bash
# Practice
mkdir -p ~/day1/scripts ~/day1/configs

touch ~/day1/configs/app.conf
touch ~/day1/scripts/deploy.sh

chmod 644 ~/day1/configs/app.conf
chmod 755 ~/day1/scripts/deploy.sh

ls -la ~/day1/configs/
ls -la ~/day1/scripts/

# Change ownership
sudo chown root:root ~/day1/configs/app.conf
ls -la ~/day1/configs/app.conf
sudo chown ubuntu:ubuntu ~/day1/configs/app.conf   # change back
```

---

## Part 4 — Mini Project: `log_report.sh` (35 min)

This script solves the 3am problem: scan a directory for old log files and report their size and path.

```bash
mkdir -p ~/projects/day1
nano ~/projects/day1/log_report.sh
```

Paste this in — **read every line and understand it before moving on:**

```bash
#!/bin/bash
set -euo pipefail
# set -e  → exit if any command fails
# set -u  → treat unset variables as errors
# set -o pipefail → fail if any command in a pipe fails

TARGET_DIR="${1:-/var/log}"   # first arg, default /var/log
DAYS="${2:-7}"                # second arg, default 7

echo "======================================================="
echo " Log File Report"
echo " Directory : ${TARGET_DIR}"
echo " Older than: ${DAYS} days"
echo " Generated : $(date)"
echo "======================================================="

count=0

while IFS= read -r -d '' file; do
  size=$(du -sh "$file" 2>/dev/null | cut -f1)
  modified=$(stat -c '%y' "$file" | cut -d'.' -f1)
  echo "  [${size}]  ${modified}  ${file}"
  ((count++))
done < <(find "$TARGET_DIR" -name "*.log" -mtime +"$DAYS" -type f -print0 2>/dev/null)

echo "-------------------------------------------------------"
echo " Total files found: ${count}"
echo "======================================================="
```

Make it executable and run it:

```bash
chmod +x ~/projects/day1/log_report.sh

# Run with defaults (scans /var/log, files older than 7 days)
./projects/day1/log_report.sh

# Run on a different directory with 1-day threshold
./projects/day1/log_report.sh /var/log 1

# Run on /tmp
./projects/day1/log_report.sh /tmp 0
```

### What each part does

| Line | Purpose |
|------|---------|
| `set -euo pipefail` | Production-safe script header — fail fast on any error |
| `${1:-/var/log}` | Use first argument, fall back to `/var/log` if not given |
| `while IFS= read -r -d ''` | Safely read filenames that may contain spaces |
| `find ... -print0` | Output filenames separated by null byte (handles spaces) |
| `du -sh "$file"` | Human-readable size of each file |
| `stat -c '%y'` | Get last-modified timestamp |
| `((count++))` | Increment counter |

---

## Commands Cheat Sheet

| Command | What it does |
|---------|-------------|
| `ls -la` | List all files with permissions, owner, size |
| `ls -lhS` | Sort by size, human-readable |
| `find / -name "*.log" -mtime +7` | Find .log files older than 7 days |
| `du -sh *` | Disk usage of each item in current dir |
| `df -h` | Free space on all mounted filesystems |
| `chmod 755 file` | rwxr-xr-x — standard for scripts |
| `chmod 600 file` | rw------- — SSH keys and secrets |
| `chown user:group file` | Change file owner and group |
| `stat filename` | Full metadata: permissions, timestamps, inode |
| `2>/dev/null` | Redirect errors to trash — suppress noise |
| `lsblk` | List block devices (disks) |

---

## Interview Questions

### Basic

**Q: What is the Linux filesystem hierarchy? Name the key directories.**

> `/etc` — config files, `/var` — variable data (logs), `/home` — user dirs, `/usr` — programs and binaries, `/tmp` — temp files cleared on reboot, `/proc` — virtual filesystem with live kernel/process info, `/bin` and `/sbin` — essential system binaries.

---

**Q: What does `chmod 755` mean?**

> `rwxr-xr-x` — owner gets read+write+execute (7=4+2+1), group gets read+execute (5=4+1), others get read+execute (5=4+1). Standard for scripts and directories everyone should be able to read and execute but only the owner can modify.

---

**Q: What is the difference between absolute and relative paths?**

> Absolute path starts from root: `/home/ubuntu/scripts/deploy.sh` — always works from anywhere. Relative path depends on your current location: `./scripts/deploy.sh`. In production scripts, always use absolute paths to avoid bugs.

---

**Q: How do you find all files modified in the last 24 hours?**

> `find / -mtime -1 -type f 2>/dev/null` — `-mtime -1` means "modified less than 1 day ago". Use `-mtime +7` for "older than 7 days". Add `-name "*.log"` to filter by extension.

---

### Mid-level

**Q: A disk is at 95% — walk me through how you'd diagnose it.**

> 1. `df -h` — see which filesystem is full.
> 2. `du -sh /* 2>/dev/null` — find the largest top-level directories.
> 3. Drill down: `du -sh /var/*` then `du -sh /var/log/*`.
> 4. `find /var/log -name "*.log" -size +100M` — large log files.
> 5. `lsof | grep deleted` — files held open by processes but already deleted, still consuming disk. This last one is a common production gotcha.

---

**Q: What is the sticky bit and when would you use it?**

> The sticky bit on a directory means only the file's owner (or root) can delete it, even if others have write permission. Set with `chmod +t` or `chmod 1777`. Classic example: `/tmp` has sticky bit (`drwxrwxrwt`) so any user can write temp files, but can't delete other users' files.

---

**Q: What is the difference between a hard link and a symbolic link?**

> Hard link: another directory entry pointing to the same inode. Deleting the original doesn't remove the data — both names must be removed. Cannot cross filesystems. Soft link (symlink): a pointer to a path. If the original is deleted, the symlink breaks. Can cross filesystems. `ln file hardlink` vs `ln -s file softlink`.

---

**Q: What is `/proc` and why is it important for DevOps?**

> `/proc` is a virtual filesystem — the kernel exposes live system info as files. Key examples: `/proc/cpuinfo`, `/proc/meminfo`, `/proc/PID/fd` (open file descriptors), `/proc/sys/` (tunable kernel parameters). DevOps use: check process limits with `/proc/PID/limits`, tune network stack via `/proc/sys/net`, diagnose memory leaks with `/proc/PID/status`.

---

**Q: What does `set -euo pipefail` do in a bash script?**

> `set -e` — exit immediately if any command fails. `set -u` — treat unset variables as errors (catches typos). `set -o pipefail` — if any command in a pipe fails, the whole pipe fails (without this, only the last command's exit code matters). Combined: `-euo pipefail` is the standard production-safe header for all bash scripts.

---

### Senior

**Q: How does Linux file permission work at the kernel level? What is an inode?**

> Every file has an inode — a data structure storing: file type, permission bits, owner UID/GID, timestamps, size, and pointers to data blocks. Directory entries just map names → inode numbers. When you access a file, the kernel checks the inode's UID/GID against your process's effective UID/GID. `chmod` modifies the inode's mode bits. `stat filename` shows the inode number and all metadata.

---

**Q: A process is holding a deleted log file open — disk space is not freed. How do you fix it?**

> Find it: `lsof | grep deleted` — shows the PID and file descriptor.
> Options:
> 1. Restart the process — cleanest approach, frees the fd.
> 2. If you can't restart: truncate the file via its fd with `> /proc/PID/fd/FD_NUMBER` — frees the space without killing the process.
>
> This is a real production technique used when you can't restart a critical service.

---

**Q: How would you secure a Linux server after initial provisioning?**

> 1. Disable root SSH login: `PermitRootLogin no` in `/etc/ssh/sshd_config`
> 2. SSH key auth only — disable passwords: `PasswordAuthentication no`
> 3. Create a dedicated deploy user, add to sudo, restrict sudo to specific commands
> 4. Configure UFW — deny all inbound, allow only port 22 and app ports
> 5. Set up fail2ban to block brute force attempts
> 6. Audit SUID/SGID files: `find / -perm /6000`
> 7. Use auditd for file access logging
> 8. Enable unattended-upgrades for automatic security patches

---

## Verify Before You Finish

Answer these without looking:

1. What does `chmod 600` mean in rwx notation?
2. What does `2>/dev/null` do and why is it useful?
3. What is the difference between `/etc` and `/var`?
4. Why does `/proc/cpuinfo` exist even though it is not a real file?
5. What command shows which files are eating the most disk space in the current directory?

---




