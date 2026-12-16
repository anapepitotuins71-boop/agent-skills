# Agent Skills Pack

Seven open-source skills for AI coding agents, published to the [skills.sh](https://skills.sh) ecosystem. Install any of them with a single command.

## Skills

| Skill | What it does | Install |
|---|---|---|
| **regex-master** | Build, explain, test, and optimize regexes; detects ReDoS; covers JS/Python/PCRE/Go/Rust flavors | `npx skills add anapepitotuins71-boop/agent-skills@regex-master` |
| **dns-doctor** | One-command DNS sweep: NS, CNAME chains, TTL, propagation, SPF/DKIM/DMARC email auth | `npx skills add anapepitotuins71-boop/agent-skills@dns-doctor` |
| **cron-doctor** | Debug cron jobs and systemd timers: syntax, PATH failures, DST traps, overlaps | `npx skills add anapepitotuins71-boop/agent-skills@cron-doctor` |
| **git-bisect** | Automate regression hunting with `git bisect run` + scriptable test contract | `npx skills add anapepitotuins71-boop/agent-skills@git-bisect` |
| **a11y-audit** | WCAG 2.2 AA audit with manual checklist and axe-core rule mapping | `npx skills add anapepitotuins71-boop/agent-skills@a11y-audit` |
| **color-palette** | Build and validate accessible color palettes; runnable WCAG contrast checker | `npx skills add anapepitotuins71-boop/agent-skills@color-palette` |
| **spanish-content** | Native-quality Spanish copy: LatAm/Spain variants, tú/usted/voseo, localization | `npx skills add anapepitotuins71-boop/agent-skills@spanish-content` |

> Published at [github.com/anapepitotuins71-boop/agent-skills](https://github.com/anapepitotuins71-boop/agent-skills).

## Layout

```
<skill>/
├── SKILL.md          # procedure + triggers (what the agent loads)
├── references/       # tables of truth: checklists, syntax, mappings
└── scripts/          # executable helpers (bash / python, no exotic deps)
```

Each `SKILL.md` starts with YAML frontmatter (`name`, `description`) — the `description` is what agents match against when deciding to load the skill.

## Using a skill locally

```bash
# install globally for your agent
npx skills add ./regex-master -g -y

# or copy into your project's skills directory
cp -r regex-master /your/project/.claude/skills/
```

## Scripts

| Script | Requires | Purpose |
|---|---|---|
| `regex-master/scripts/test-regex.sh` | bash + node/python/pcre/go | Run a regex against must-match / must-not-match cases |
| `dns-doctor/scripts/dns-check.sh` | bash + dig | Full DNS health sweep with mail-auth checks |
| `cron-doctor/scripts/cron-lint.sh` | bash | Validate crontab lines: ranges, `%` traps, overlap, DST |
| `git-bisect/scripts/bisect-auto.sh` | bash + git | One-command bisect with proper exit-code contract and auto-reset |
| `color-palette/scripts/check-contrast.py` | python3 | WCAG contrast validation for pairs and full palettes |

All scripts are dependency-light by design: `bash`, `git`, `dig`, `python3` — nothing to `npm install`.

## Verifying a contribution

```bash
# frontmatter parses
head -5 <skill>/SKILL.md

# scripts are executable and show usage
chmod +x */scripts/*.sh
./regex-master/scripts/test-regex.sh 2>&1 | head -5

# lint the crontab validator on a known-bad line
./cron-doctor/scripts/cron-lint.sh "99 * * * * /bin/true"   # should FAIL
```

## License

MIT — use, modify, and redistribute freely.
