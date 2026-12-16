# Cron Syntax Reference

## Field table

| Field | Values | Special |
|---|---|---|
| minute | 0–59 | `*` `,` `-` `/` |
| hour | 0–23 | `*` `,` `-` `/` |
| day of month | 1–31 | `*` `,` `-` `/` `L` (Vixie cron) |
| month | 1–12 or Jan–Dec | `*` `,` `-` `/` |
| day of week | 0–7 (0 and 7 = Sun) or Sun–Sat | `*` `,` `-` `/` |

> **Vixie-cron rule:** if BOTH day-of-month and day-of-week are restricted (not `*`), the job runs when **either** matches (OR, not AND). To get AND, use `0 0 1 * 1`-style reasoning carefully — the common workaround is `0 0 1 * 1` runs on the 1st AND every Monday, not "the 1st if it's a Monday".

## Operators

| Syntax | Meaning | Example |
|---|---|---|
| `*` | every value | `* * * * *` = every minute |
| `,` | list | `0 9,17 * * *` = 09:00 and 17:00 |
| `-` | range | `0 9-17 * * *` = hourly, 9am–5pm |
| `/` | step | `*/15 * * * *` = every 15 min |
| `*/n` over range | step through range | `0 8-20/2 * * *` = 08,10,...,20 |

## Practical recipes

| Intent | Expression |
|---|---|
| Every minute | `* * * * *` |
| Every 5 minutes | `*/5 * * * *` |
| Every hour on the hour | `0 * * * *` |
| Every day at 03:00 | `0 3 * * *` |
| Weekdays at 09:00 | `0 9 * * 1-5` |
| Sundays at midnight | `0 0 * * 0` |
| 1st of month at 00:05 | `5 0 1 * *` |
| Last day of month (Vixie) | `0 23 28-31 * *` + check next day is 1st, or use `L` where supported |
| Every 2 hours during business hours | `0 9-17/2 * * 1-5` |
| Quarterly | `0 0 1 1,4,7,10 *` |
| Twice a day, 06:30 and 18:30 | `30 6,18 * * *` |

## Special strings (Vixie/systemd-adjacent)

| String | Equivalent |
|---|---|
| `@reboot` | at startup (once, after boot completes) |
| `@hourly` | `0 * * * *` |
| `@daily` / `@midnight` | `0 0 * * *` |
| `@weekly` | `0 0 * * 0` |
| `@monthly` | `0 0 1 * *` |
| `@yearly` / `@annually` | `0 0 1 1 *` |

These go in the FIRST field, replacing the 5 time fields:
```
@reboot /usr/local/bin/seed-cache.sh
```

## Where cron entries live

| Location | Owner | Notes |
|---|---|---|
| `crontab -e` | that user | per-user; `crontab -l` to list; `crontab -r` to remove (all!) |
| `/etc/crontab` | root | system-wide; has an extra USER field after the time fields |
| `/etc/cron.d/` | root | separate file per job, same format as /etc/crontab (with USER) |
| `/etc/cron.hourly/` etc. | root | run by run-parts at the interval; scripts must be executable, no dots in name |
| `/var/spool/cron/` | root | raw storage — never edit directly, use crontab |

**The extra USER field trips everyone up:**
```
# /etc/cron.d/myjob — note the 6th field is the username
30 2 * * *  deploy  /opt/app/backup.sh
# vs crontab -e:
30 2 * * *  /opt/app/backup.sh
```

## Environment in cron

Minimal by default:
- `SHELL=/bin/sh` (Debian) or `/bin/bash` (some RHEL configs)
- `HOME` = the crontab owner's home
- `PATH=/usr/bin:/bin` (often narrower than you think)
- `LOGNAME`, `PWD` (some implementations)

Everything else you need must be exported in the crontab:
```
PATH=/usr/local/bin:/usr/bin:/bin
TZ=UTC
APP_ENV=production
0 3 * * * /opt/app/backup.sh >> /var/log/backup.log 2>&1
```

## Quick lint rules

A cron line is invalid if:
- Fewer or more than 5 time fields (6th must be a user in /etc/crontab or /etc/cron.d)
- A field contains a value outside its range (minute 60, hour 24, month 13)
- Names used where only numbers allowed (or vice versa — `MON` vs `1`)
- Mixed `,` `-` `/` in an invalid order (`1-5/2/3`)
- `@keyword` followed by time fields instead of a command
