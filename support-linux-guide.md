# Linux Support Guide

This guide covers the core Linux skills you need for an application support role. You won't need to touch the application internals — but you do need to be comfortable navigating the system, managing files, reading logs, and keeping services running.

Everything here is hands-on. The best way to learn is to try each command yourself.

---

## Table of Contents

1. [Getting Your Bearings](#1-getting-your-bearings)
2. [Navigating the Filesystem](#2-navigating-the-filesystem)
3. [Working with Files](#3-working-with-files)
4. [Permissions](#4-permissions)
5. [Using sudo](#5-using-sudo)
6. [Managing Services](#6-managing-services)
7. [Reading and Searching Logs](#7-reading-and-searching-logs)
8. [Checking System Health](#8-checking-system-health)
9. [Network Basics](#9-network-basics)
10. [Useful Habits](#10-useful-habits)

---

## 1. Getting Your Bearings

Before you do anything, know where you are and who you are.

```bash
whoami          # your current username
hostname        # the name of the machine you're on
pwd             # print working directory — where you are right now
date            # current date and time on the server
uptime          # how long the server has been running
```

> **Tip:** Servers often live in a different timezone than you. Always check `date` when correlating logs with a user-reported issue time.

---

## 2. Navigating the Filesystem

### Moving Around

```bash
ls              # list files in current directory
ls -la          # long format, show hidden files, with permissions and sizes
cd /var/log     # go to an absolute path
cd ..           # go up one directory
cd ~            # go to your home directory
cd -            # go back to where you just were
```

### Finding Things

```bash
find /var/log -name "*.log"             # find all .log files under /var/log
find /etc -name "apache2.conf"          # find a specific config file
find /var/log -newer /tmp/marker        # files modified more recently than a reference file
```

### Key Directories to Know

| Path | What's in it |
|---|---|
| `/etc` | Configuration files for the OS and applications |
| `/var/log` | Log files — you'll spend a lot of time here |
| `/var/www` | Default web root (Apache serves files from here) |
| `/tmp` | Temporary files, cleared on reboot |
| `/home` | User home directories |
| `/opt` | Third-party / manually installed applications |
| `/usr/local` | Locally installed software |
| `/run` | Runtime data: PIDs, sockets, lock files |

---

## 3. Working with Files

### Viewing File Contents

```bash
cat file.txt            # dump entire file to screen
less file.txt           # scroll through a file (q to quit, / to search)
head -n 50 file.txt     # first 50 lines
tail -n 50 file.txt     # last 50 lines
tail -f /var/log/syslog # follow a log in real time (Ctrl+C to stop)
tail -n 100 -f app.log  # last 100 lines, then follow
```

`less` is your friend for large files. `tail -f` is essential when watching a live issue.

### Copying and Moving

```bash
cp file.txt file.txt.bak                # copy a file (make a backup before editing!)
cp -r /etc/apache2 /tmp/apache2-backup  # copy a directory recursively
mv oldname.txt newname.txt              # rename a file
mv file.txt /tmp/                       # move a file to another directory
```

> **Always make a `.bak` copy before editing a config file.** It takes two seconds and saves a lot of pain.

### Deleting Files

```bash
rm file.txt             # delete a file (no undo)
rm -r /tmp/old-stuff    # delete a directory and everything in it
```

> **Be careful with `rm`.** There is no recycle bin. When in doubt, move the file to `/tmp` instead of deleting it.

### Editing Files

For quick edits, `nano` is the most beginner-friendly editor:

```bash
nano /etc/someapp/config.ini
```

- `Ctrl+O` then Enter to save
- `Ctrl+X` to exit
- `Ctrl+W` to search

---

## 4. Permissions

Every file has an owner, a group, and a set of read/write/execute permissions.

```bash
ls -la /var/log/app.log
# -rw-r--r-- 1 root adm 24601 May 1 09:00 app.log
#  │││││││││
#  ││││││││└─ other: can read
#  │││││││└── other: cannot write
#  ││││││└─── other: cannot execute
#  │││││└──── group: can read
#  ││││└───── group: cannot write
#  │││└────── group: cannot execute
#  ││└──────── owner: can read
#  │└───────── owner: can write
#  └────────── owner: cannot execute  (- means no execute, d means directory)
```

### Changing Permissions

```bash
chmod 644 file.txt          # owner read/write, group/others read only (common for files)
chmod 755 /usr/local/bin/myscript   # owner full, group/others read+execute (common for scripts/dirs)
chmod +x script.sh          # add execute permission for everyone
chmod -x script.sh          # remove execute permission
```

### Changing Ownership

```bash
chown user:group file.txt           # change owner and group
chown -R www-data:www-data /var/www/html    # recursively change ownership
```

Common owners you'll see:
- `root` — system-level
- `www-data` — Apache web server
- `syslog` — logging daemon

---

## 5. Using sudo

`sudo` lets you run a command as another user (usually `root`). Most system tasks require it.

```bash
sudo command                    # run a single command as root
sudo -u www-data command        # run as a specific user
sudo -i                         # open a root shell (use sparingly, exit when done)
sudo !!                         # re-run the last command with sudo (very handy)
```

### What sudo logs

Every `sudo` command is logged. You can see them:

```bash
sudo grep sudo /var/log/auth.log | tail -20
```

This is useful both for auditing and for retracing your own steps.

> **Rule of thumb:** Use `sudo` for individual commands rather than opening a root shell. It keeps the audit trail cleaner and reduces the chance of accidentally damaging something.

---

## 6. Managing Services

Applications on Ubuntu run as **systemd services**. The tool you'll use is `systemctl`.

```bash
sudo systemctl status apache2       # is the service running? any recent errors?
sudo systemctl start apache2        # start the service
sudo systemctl stop apache2         # stop it
sudo systemctl restart apache2      # stop then start (use after config changes)
sudo systemctl reload apache2       # reload config without dropping connections (if supported)
sudo systemctl enable apache2       # start automatically on boot
sudo systemctl disable apache2      # don't start on boot
```

### Reading Service Status

```
● apache2.service - The Apache HTTP Server
     Loaded: loaded (/lib/systemd/system/apache2.service; enabled)
     Active: active (running) since Thu 2026-05-01 08:00:00 UTC; 2h ago
    Process: 1234 ExecStart=...
   Main PID: 1235 (apache2)
```

- `active (running)` — all good
- `inactive (dead)` — not running
- `failed` — crashed, check logs immediately

### Checking Service Logs with journalctl

`journalctl` reads the systemd journal — structured logs from all services.

```bash
sudo journalctl -u apache2                  # all logs for apache2
sudo journalctl -u apache2 -n 50           # last 50 lines
sudo journalctl -u apache2 -f              # follow live (like tail -f)
sudo journalctl -u apache2 --since "1 hour ago"
sudo journalctl -u apache2 --since "2026-05-01 09:00" --until "2026-05-01 10:00"
sudo journalctl -p err -u apache2          # errors only
```

---

## 7. Reading and Searching Logs

### Finding Log Files

Common locations:

```
/var/log/syslog         — general system log
/var/log/auth.log       — login attempts, sudo usage, SSH
/var/log/apache2/       — web server access and error logs
/var/log/dpkg.log       — package install/remove history
```

Application logs may also live in `/var/log/<appname>/` or `/opt/<appname>/logs/` — ask where yours are.

### grep — Your Most Important Tool

`grep` searches for matching lines in a file.

```bash
grep "ERROR" app.log                    # lines containing ERROR
grep -i "error" app.log                 # case-insensitive
grep -n "ERROR" app.log                 # show line numbers
grep -c "ERROR" app.log                 # count matching lines
grep -v "DEBUG" app.log                 # exclude lines containing DEBUG
grep -v "healthcheck" access.log        # filter out noise (health checks, monitoring pings)
```

### -E for Multiple Patterns (Extended Regex)

`-E` enables extended regular expressions, letting you match multiple things at once:

```bash
grep -E "ERROR|WARN|CRITICAL" app.log          # lines with any of these
grep -E "user(123|456|789)" app.log            # specific user IDs
grep -E "timeout|connection refused" app.log   # two different error phrases
```

### Combining grep with Pipes

You can chain greps together to progressively narrow results:

```bash
# Start broad, exclude noise, keep what matters
grep "ERROR" app.log | grep -v "known_flaky_error" | grep "payment"

# Find errors from a specific hour
grep "2026-05-01 14:" app.log | grep "ERROR"

# Find errors, excluding health checks, for a specific user
grep "ERROR" access.log | grep -v "healthcheck" | grep "user_id=42"
```

Think of it as a funnel: each `|` narrows the results further.

### Context Lines — See What Happened Before/After an Error

```bash
grep -A 5 "FATAL" app.log      # 5 lines After the match
grep -B 5 "FATAL" app.log      # 5 lines Before the match
grep -C 5 "FATAL" app.log      # 5 lines of Context (before and after)
```

This is invaluable — the error line alone often doesn't tell you what caused it.

### Counting and Summarising

```bash
grep "ERROR" app.log | wc -l                    # how many errors total?
grep "ERROR" app.log | grep -oE "code=[0-9]+" | sort | uniq -c | sort -rn
# ^ extract error codes, count occurrences, sort by most frequent
```

### Searching Compressed / Rotated Logs

Logs are often rotated and compressed (`.gz` files). Use `zgrep` and `zcat` instead of `grep`/`cat`:

```bash
zgrep "ERROR" /var/log/apache2/error.log.2.gz
zcat /var/log/syslog.3.gz | grep "May 01"
```

### Real-time Monitoring

```bash
tail -f /var/log/apache2/error.log
tail -f /var/log/app.log | grep --line-buffered "ERROR"    # follow and filter live
```

---

## 8. Checking System Health

When something seems wrong, these commands give you a quick snapshot.

### Disk Space

Running out of disk is a common cause of application failures.

```bash
df -h               # disk usage for all mounted filesystems (-h = human readable)
du -sh /var/log/*   # how much space each log directory is using
du -sh /opt/myapp   # how big is the application directory
```

Watch for any filesystem at 90%+ — that's a problem waiting to happen.

### Memory

```bash
free -h             # total / used / free RAM and swap
```

If swap usage is high, the server is under memory pressure. Note it and escalate.

### CPU and Running Processes

```bash
top                 # live view of CPU/memory by process (q to quit)
ps aux              # snapshot of all running processes
ps aux | grep apache2   # is the process actually running?
```

In `top`, press `M` to sort by memory, `P` to sort by CPU.

### Who's Logged In

```bash
who                 # who is currently logged in
last | head -20     # recent logins
last reboot         # when did the server last reboot?
```

---

## 9. Network Basics

You don't need to be a network engineer, but a few checks go a long way.

### Is the Application Responding?

```bash
curl -I http://localhost/             # HTTP headers from the local web server
curl -s -o /dev/null -w "%{http_code}" http://localhost/healthcheck  # just the status code
curl -v http://localhost/api/status   # verbose, shows full request/response
```

### Is a Port Listening?

```bash
ss -tlnp                        # all listening TCP ports and what process owns them
ss -tlnp | grep :8080           # is something listening on port 8080?
```

### Basic Connectivity

```bash
ping -c 4 8.8.8.8               # can we reach the internet?
ping -c 4 database-server       # can we reach another internal server?
```

### DNS

```bash
nslookup myapp.example.com      # what IP does a hostname resolve to?
```

---

## 10. Useful Habits

### Command History

```bash
history             # your recent commands
history | grep grep # find a specific command you used before
Ctrl+R              # reverse search through history — start typing to find it
!!                  # repeat the last command
!ssh                # repeat the last command that started with "ssh"
```

### Before You Change Anything

1. **Make a backup:** `cp file.conf file.conf.bak`
2. **Check the service status before and after:** `systemctl status appname`
3. **Know how to undo:** can you roll back? who do you call if it goes wrong?
4. **Write down what you did.** Even a quick Slack message to yourself works.

### When Something Is Broken — A Starting Checklist

```
1. Is the service running?          → systemctl status <service>
2. When did it start failing?       → check logs around that time
3. Any errors in the logs?          → journalctl -u <service> -n 100
4. Did anything change recently?    → last reboot, dpkg.log, git log
5. Is disk space OK?                → df -h
6. Is memory OK?                    → free -h
7. Is the port responding?          → curl / ss -tlnp
```

### Shortcuts Worth Knowing

| Shortcut | What it does |
|---|---|
| `Ctrl+C` | Kill the running command |
| `Ctrl+Z` | Suspend a command (bring back with `fg`) |
| `Ctrl+L` | Clear the screen |
| `Ctrl+R` | Search command history |
| `Tab` | Autocomplete file/command names |
| `Tab Tab` | Show all possible completions |
| `q` | Quit `less`, `top`, `man` |

### Reading Manual Pages

Almost every command has built-in documentation:

```bash
man grep        # full manual for grep
man systemctl
grep --help     # shorter quick reference
```

---

## Quick Reference Card

```
NAVIGATE
  pwd / ls -la / cd <path> / find

FILES
  cat / less / head / tail -f
  cp / mv / rm
  nano (editor)

PERMISSIONS
  ls -la / chmod / chown

SUDO
  sudo <command> / sudo -i (use sparingly)

SERVICES
  systemctl status / start / stop / restart / reload

LOGS
  tail -f <logfile>
  journalctl -u <service> -f
  grep "pattern" file
  grep -E "one|two|three" file
  grep -v "exclude_this" file
  grep -C 5 "ERROR" file
  pipe: grep "ERROR" file | grep -v "noise" | grep "specific_thing"
  zgrep (for .gz files)

HEALTH
  df -h / free -h / top / ps aux

NETWORK
  curl / ss -tlnp / ping
```
