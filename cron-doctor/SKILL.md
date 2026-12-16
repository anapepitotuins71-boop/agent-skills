---
name: cron-doctor
description: Debug and write cron jobs and systemd timers. Use when the user says "cron not running", "my scheduled job doesn't fire", "write a cron expression", "schedule this task", "systemd timer", "why does my job run twice", "timezone issue", or needs help with crontab syntax, OnCalendar, anacron, or overlapping runs. Covers silent failures like PATH, redirection, DST, and environment differences between shell and cron.
---

# Cron Doctor

Diagnose why a scheduled job isn't running (or runs wrong), and write correct cron expressions and systemd timers.

## When to Use This Skill

- "My cron job isn't firing" / "runs but produces no output"
- "Convert this schedule to a cron expression"
- "Should this be cron or a systemd timer?"
- "It ran twice at the DST change" / "ran at the wrong hour"
- Jobs work interactively but fail under cron

## Procedure

### 1. Establish the facts

Ask or check:

1. **What should happen, and what happens instead?** (never fires / fires wrong time / fires twice / fires but no effect)
2. **Where is it defined?** `crontab -l` (user), `/etc/crontab`, `/etc/cron.d/`, or `systemctl list-timers`
3. **Who runs it** — root vs user vs a service account (different PATH, different permissions)
4. **When did it last work?** What changed since?

### 2. The seven silent killers (check in this order)

Most "cron isn't running" reports are one of these:

| # | Cause | Signature | Fix |
|---|---|---|---|
| 1 | **No PATH in cron's environment** | works interactively, `command not found` in mail/logs | `PATH=/usr/local/bin:/usr/bin:/bin` at top of crontab, or use absolute paths everywhere |
| 2 | **Output discarded** | job "runs" but you never see anything | `>> /var/log/job.log 2>&1` — cron only mails stdout/stderr if a MTA exists (often none) |
| 3 | **Wrong user's crontab** | you edited one place, it reads another | `crontab -l` as the right user; check `/etc/cron.d/` |
| 4 | **Relative paths / wrong working directory** | file-not-found errors only under cron | `cd /app && ./script.sh` or absolute paths in the script |
| 5 | **Environment differences** | env vars missing, different `$HOME` | cron sets minimal env: `HOME`, `PATH`, `SHELL` only. Export what you need explicitly |
| 6 | **Service stopped / machine asleep** | job queued but nothing ran | `systemctl status cron` (or `crond`), check uptime, check `anacron` for laptops |
| 7 | **Syntax silently wrong** | entire line rejected | See section 3 — a typo makes cron ignore the line with no error |

### 3. Validate the syntax

Cron uses **5 time fields** (6 if seconds are supported — Debian's `cron` doesn't, `systemd` does):

```
┌───────────── minute (0-59)
│ ┌───────────── hour (0-23)
│ │ ┌───────────── day of month (1-31)
│ │ │ ┌───────────── month (1-12)
│ │ │ │ ┌───────────── day of week (0-7, 0 and 7 = Sunday)
│ │ │ │ │
* * * * * command
```

**Common mistakes:**

| Written | Means | Meant |
|---|---|---|
| `0 * * * *` | every hour at :00 | ✓ if intended |
| `* 0 * * *` | every minute during hour 0 (00:00–00:59) | `0 0 * * *` for midnight |
| `0 0 * 8 *` | midnight only in August | `0 0 * * 1` for Mondays |
| `0 0 * * 1-5` | Mon–Fri ✓ | — |
| `0 0 * * MON` | **invalid** — names are only in some implementations | use `1` |
| `*/15 * * * *` | :00 :15 :30 :45 ✓ | — |
| `0 8-18 * * *` | hourly 08:00–18:00 ✓ | — |
| `0 0 30 2 *` | Feb 30 = never runs | — |

Special strings: `@reboot`, `@hourly`, `@daily`/`@midnight`, `@weekly`, `@monthly`, `@yearly`/`@annually`.

Use `scripts/cron-lint.sh` to validate a line before installing it.

### 4. Timezone and DST

- Cron uses the **system timezone** of the machine. `date` tells you which.
- User crontabs follow the user's TZ if set; otherwise system TZ.
- **DST traps:**
  - Job at `02:30` on a spring-forward day → that hour **doesn't exist**; behavior is implementation-dependent (Debian cron skips it, some run at 03:00, some run immediately)
  - Job at `02:30` on fall-back day → that hour happens **twice**; some crons run it twice
  - `*/15`-style jobs keep correct wall-clock spacing but may skip/repeat an hour
- **Fix:** schedule jobs outside 01:30–03:30 local time, or use UTC (`TZ=UTC` in the crontab), or for systemd use `OnCalendar` with explicit `UTC` suffix.

### 5. Overlaps and missed runs

- A job that takes longer than its interval will overlap itself. Check duration: `time ./job.sh`
- Cron has **no catch-up**: if the machine was off at the scheduled time, the job simply doesn't run (unless `anacron` / systemd `Persistent=true`)
- Fix overlap with a lock:
  ```bash
  exec 9>/tmp/job.lock
  flock -n 9 || { echo "already running"; exit 0; }
  ```
- Fix missed runs: `anacron` (day granularity) or systemd `Persistent=true` (exact catch-up on boot)

### 6. systemd timers — when to prefer them

```
# myjob.timer
[Timer]
OnCalendar=Mon..Fri 09:00
Persistent=true
RandomizedDelaySec=5m

[Install]
WantedBy=timers.target
```

Advantages over cron: logs (`journalctl -u myjob`), `systemctl list-timers` shows next/last run, catch-up via `Persistent`, dependency ordering, sandboxing.

Match unit pair: `myjob.timer` + `myjob.service`. Enable with `systemctl enable --now myjob.timer`.

Full reference: `references/systemd-timers.md`

### 7. Verify it actually ran

```bash
grep CRON /var/log/syslog | tail -20          # Debian/Ubuntu (or journalctl -u cron)
grep CRON /var/log/cron | tail -20            # RHEL/CentOS
systemctl list-timers --all | head            # systemd
tail -f /var/log/your-job.log                 # if you added redirection
```

Test the command **exactly as cron would** — minimal env, non-interactive shell:
```bash
env -i HOME=$HOME PATH=/usr/bin:/bin SHELL=/bin/sh /bin/sh -c 'your command'
```
If it fails there but works in your terminal, it's an environment problem (cause #1/#5).

## Reference Files

- `references/cron-syntax.md` — full field table, ranges, steps, special strings
- `references/systemd-timers.md` — OnCalendar syntax, timer options, unit templates
- `references/common-failures.md` — expanded failure catalog with log signatures
