# Systemd Timers Reference

## Anatomy — always a pair

```
/etc/systemd/system/backup.service      # what runs
/etc/systemd/system/backup.timer        # when it runs
```

### backup.service
```ini
[Unit]
Description=Nightly backup
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=deploy
WorkingDirectory=/opt/app
Environment=APP_ENV=production
ExecStart=/opt/app/backup.sh
StandardOutput=append:/var/log/backup.log
StandardError=append:/var/log/backup.log
```

### backup.timer
```ini
[Unit]
Description=Nightly backup schedule

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true
RandomizedDelaySec=10m
AccuracySec=1min

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now backup.timer
systemctl list-timers backup.timer      # next/last run
journalctl -u backup.service            # logs
```

## OnCalendar syntax (ISO-8601-ish, NOT cron)

```
OnCalendar= Day Time
            └─────── format: YYYY-MM-DD HH:MM:SS
```

| Intent | OnCalendar | Cron equivalent |
|---|---|---|
| Every day 03:00 | `*-*-* 03:00:00` | `0 3 * * *` |
| Hourly | `hourly` (or `*-*-* *:00:00`) | `0 * * * *` |
| Every 15 min | `*:*:0/15` | `*/15 * * * *` |
| Weekdays 09:00 | `Mon..Fri *-*-* 09:00:00` | `0 9 * * 1-5` |
| Sundays 00:00 | `Sun *-*-* 00:00:00` | `0 0 * * 0` |
| 1st of month 00:05 | `*-01-01 00:05:00`? no → `*-*-01 00:05:00` | `5 0 1 * *` |
| Every 2 hours | `*-*-* *:00/2:00` | `0 */2 * * *` |
| Mondays and Thursdays | `Mon,Thu *-*-* 08:00:00` | `0 8 * * 1,4` |
| Specific date | `2026-12-25 00:00:00` | — |
| Quarterly | `*-01,04,07,10-01 00:00:00` | — |

Key differences from cron:

| Feature | cron | systemd |
|---|---|---|
| Missed while off | skipped (unless anacron) | **caught up** if `Persistent=true` |
| Next run visible | no | `systemctl list-timers` |
| Logs | mail or your redirection | `journalctl -u <unit>` |
| Jitter | none | `RandomizedDelaySec` spreads load |
| Timezone | system TZ | suffix: `OnCalendar=... UTC` or `TZ=` |

## Timer options

| Option | Purpose | Typical value |
|---|---|---|
| `Persistent=true` | run missed jobs after boot | **yes** for backups, no for reports |
| `RandomizedDelaySec` | random delay after trigger (thundering-herd protection) | `5m`–`30m` |
| `AccuracySec` | how precisely systemd must wake (higher = more power saved) | `1min` default; `1s` for time-critical |
| `OnBootSec` | N seconds after boot | `5min` |
| `OnStartupSec` | N seconds after the manager starts | — |
| `OnUnitActiveSec` | N seconds after the unit last ran (relative schedule) | `6h` |
| `OnUnitInactiveSec` | N seconds after the unit finished | `30min` |
| `Unit=` | run a differently-named unit | `other.service` |
| `WakeSystem=true` | wake from suspend | laptops only |

**Relative vs absolute:** `OnCalendar` = wall-clock schedule. `OnUnitActiveSec=6h` = "6 hours after the last run" — drifts if runs are slow, but good for "every 6 hours regardless of when it started".

Can mix: `OnCalendar=daily` + `RandomizedDelaySec=1h` = sometime in that hour.

## Debugging commands

```bash
systemctl list-timers --all              # all timers, next/last run
systemctl status mytimer.timer
systemctl start mytimer.timer            # fire now (does NOT run the service;
                                         # it schedules per its rules)
systemctl start myservice.service        # run the unit immediately
journalctl -u myservice.service -n 50
journalctl --since "1 hour ago" | grep myservice
systemd-analyze calendar "Mon..Fri 09:00"   # expand: next 5 occurrences
systemd-analyze calendar "2026-03-08 02:30" # DST check — see if it resolves
```

`systemd-analyze calendar` is the killer tool — paste any OnCalendar expression and it prints the next firings, so you can *see* whether a DST boundary is a problem.

## Common timer mistakes

1. **Timer exists but service doesn't** → `Failed to start ... unit not found`. The pair must both be installed.
2. **Forgot `daemon-reload`** after editing → systemd still runs the old definition. Always `systemctl daemon-reload`.
3. **`WantedBy=timers.target` missing** in `[Install]` → `enable` does nothing useful.
4. **Relative schedule with no anchor** — `OnUnitActiveSec` alone on a never-run unit never fires; pair with `OnBootSec` or `OnCalendar`.
5. **`Type=oneshot` + no `RemainAfterExit`** → unit goes inactive after run; that's normal, check logs not status.
6. **DST edge** — `systemd-analyze calendar` to verify; systemd handles transitions better than cron but a nonexistent local time still shifts.
