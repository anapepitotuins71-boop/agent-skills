# Cron Failure Catalog — symptoms → root cause → fix

## A. The job never fires

### Symptom: nothing in logs at all
```
grep CRON /var/log/syslog | grep myjob    # empty
```

| Check | Command | Broken means |
|---|---|---|
| Cron daemon running? | `systemctl status cron` (Debian) / `crond` (RHEL) | start it, enable on boot |
| Line accepted? | `grep myjob /var/log/syslog` shows `REPLACING` / `(deploy)` | if absent → syntax error, line silently dropped |
| Right crontab? | `crontab -l` as that user; `ls -la /etc/cron.d/` | you edited a different one |
| Machine awake? | `uptime`; if laptop → anacron | missed window while asleep |
| Container? | containers often run **no cron**; use the orchestrator's schedule (K8s CronJob, ECS scheduled task) | install cron inside, or move the schedule out |

### Symptom: fires but command fails immediately
```
grep CRON /var/log/syslog | tail
# ... CMD (mycommand): ... /bin/sh: mycommand: not found
```
→ **PATH problem** (silent killer #1). Fix: absolute paths or `PATH=` line at top of crontab.

## B. The job fires but has no effect

| Observation | Cause | Fix |
|---|---|---|
| Log file exists but is empty | command writes to stdout, no redirect | `>> /var/log/x.log 2>&1` |
| Log file doesn't exist | script never reached that line — crashed earlier, or wrong path | run with `env -i ...` to reproduce cron's environment |
| "Permission denied" in log | wrong user, or file owned by another account | align `User=` (systemd) / crontab owner with file ownership |
| Works in terminal, not in cron | env or cwd difference | `cd /app && exec ./script.sh`, export needed vars |
| No mail received | no MTA installed (default on modern systems) | redirect to a file; cron mail is a dead end on most boxes |

**Reproduce cron's environment:**
```bash
env -i HOME="$HOME" PATH=/usr/bin:/bin SHELL=/bin/sh \
  /bin/sh -c 'cd /opt/app && /opt/app/job.sh'
```
If that fails but your shell works → environment. Compare: `env | sort` vs `env -i ... env | sort`.

## C. Wrong time

| Observation | Cause | Fix |
|---|---|---|
| Off by N hours | machine TZ ≠ what you assumed | `timedatectl`; set TZ in crontab or fix system |
| Off by 1 hour twice a year | DST transition | schedule outside 01:00–03:59, or `TZ=UTC` in crontab |
| Ran at 3:00 instead of 2:30 | 02:30 didn't exist on spring-forward day | accept, or use UTC |
| Ran twice | 02:30 existed twice on fall-back day | use UTC or systemd with `AccuracySec` |
| "Every hour" fires at odd minutes | you wrote `* 9-17 * * *` (every minute in those hours) | `0 9-17 * * *` |
| Day-of-week ignored | both DoM and DoW are restricted → OR semantics | see cron-syntax.md |

Verify what the system thinks:
```bash
date                          # current time + TZ
timedatectl                   # systemd TZ + NTP sync
grep -i TZ /etc/environment   # global TZ override
```

## D. Overlap and pile-up

**Symptom:** multiple instances running, files locked, load spikes.

```bash
pgrep -af myscript            # how many are running?
```

Fix with flock (works in any cron line):
```bash
*/5 * * * * flock -n /var/run/myscript.lock /opt/app/myscript.sh
```
or inside the script:
```bash
exec 9>/var/run/job.lock
flock -n 9 || exit 0   # another instance holds it — skip this run
```

`-n` = non-blocking (skip if busy). Drop the `-n` to wait for the lock instead.

**Missed-run behavior:**
- cron: missed = gone forever
- anacron: catches up (day granularity, good for laptops)
- systemd `Persistent=true`: catches up exactly

## E. Vixie-cron day-of-month OR day-of-week

```
0 0 1 * 1     # "the 1st AND Mondays"? NO — runs on the 1st OR any Monday
```
Both fields restricted → OR. If you truly need AND, wrap in a script:
```bash
0 0 1 * * [ "$(date +\%u)" = "1" ] || exit 0
/opt/app/special-job.sh
```
(Note the `\%` — percent signs in crontab command lines are converted to newlines; escape them.)

## F. Percent signs — the invisible corruption

In a crontab, **every unescaped `%` becomes a newline** and everything after it is fed to the command on stdin.

```cron
0 2 * * * echo 50% done        # runs: echo 50, then "done" is stdin
0 2 * * * echo 50%% done       # correct: prints 50% done
```
Common in date formats: `date +\%Y-\%m-\%d`.

## G. Quick triage flowchart

```
Job not running
├─ Is cron/service running?        no → start it
├─ Is the line in the right place? no → fix location
├─ Does syslog show the CMD?       no → syntax error / machine asleep
├─ Does it show an error?          yes → read it (usually PATH or permission)
├─ Nothing in your expected log?   → no redirect added
└─ Runs, wrong time?               → TZ / DST / field-order check above
```
