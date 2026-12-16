# Agent Skills Pack

Seven open-source skills for AI coding agents, published to the [skills.sh](https://skills.sh) ecosystem.

```bash
npx skills add anapepitotuins71-boop/agent-skills@dns-doctor   # any skill from this repo
```

## The skills — how each one works

### 🔍 regex-master

**Input:** a pasted regex, or a "match X" request.

1. **Pins the engine flavor first** (JS / Python / PCRE / Go / Rust) — Go and Rust have no lookaround or backreferences, so a pattern that works in JS can be invalid there. The `references/flavor-matrix.md` table decides what syntax is legal.
2. **Collects test cases before writing the pattern**: 3–5 must-match strings and 3–5 must-not-match near-misses. The pattern is built against both lists.
3. **Executes the pattern** against those cases via `scripts/test-regex.sh <flavor> <pattern> <cases-file>` — exit code tells you if any case failed.
4. **Audits for ReDoS**: scans for nested quantifiers `(a+)+`, overlapping alternation `(a|ab)*`, quantified groups with optional tails. If found, rewrites with one of five fixes in order: de-nest → atomic/possessive → bound the repetition → switch engine → anchor early.
5. **Delivers**: the pattern, a token-by-token decomposition table, runnable test cases, and a safe/vulnerable verdict.

### 🌐 dns-doctor

**Input:** a domain (optionally a resolver).

1. **Runs `scripts/dns-check.sh <domain>`** — 10 sections in order: NS → A/AAAA → CNAME chains → MX → TXT/SPF → CAA → DMARC → DKIM selectors → TTLs → cross-resolver diff.
2. **NS section**: if empty → delegation broken at the registrar. If answers come from a parking NS → wrong DNS host.
3. **CNAME chains**: follows up to 5 hops, detects cycles (`A → B → A`) and dangling targets (target doesn't resolve = takeover risk + outage).
4. **MX section**: resolves every exchange to an A record — an MX pointing to a host with no A record = undeliverable mail.
5. **SPF**: counts `v=spf1` records (0 = fails, >1 = `permerror`), notes the 10-DNS-lookup limit and the `-all`/`~all` ending.
6. **DMARC**: reports which policy stage you're in (`p=none` → `quarantine` → `reject`) and prints the next record to publish.
7. **Propagation check**: queries the same A record at 1.1.1.1, 8.8.8.8, 9.9.9.9 — differences between them = what propagation actually looks like; TTL values give the real ETA.
8. **Delivers**: verdict (healthy/degraded/broken) + evidence table + the exact value to paste at which provider.

### ⏰ cron-doctor

**Input:** a crontab line, a file of lines, or a "job doesn't fire" report.

1. **Validates syntax** with `scripts/cron-lint.sh`: 5 time fields, per-field ranges (minute 0–59…), reversed ranges, `step=0`, Feb-30, month-length mismatches. `--system` / `--user` force the `/etc/crontab` (with USER field) vs user-crontab parse.
2. **Flags the OR trap**: if both day-of-month AND day-of-week are restricted, cron runs when *either* matches — not both.
3. **Flags the `%` trap**: every unescaped `%` in a command becomes a newline — the line silently does something else.
4. **Flags overlap risk**: `*/5`-style schedule with no `flock` in the command → warning.
5. **Flags the DST window**: jobs at 01–03 local time can skip or double-fire at transitions.
6. **For "job never fires" reports**: walks the seven silent killers in order — narrow cron PATH (reproduce with `env -i ... /bin/sh -c`), missing `>> log 2>&1` (no MTA = output vanishes), wrong crontab, wrong cwd, stripped environment, dead daemon, dropped syntax error. Each has a log signature to grep for.
7. **Delivers**: errors (won't run) vs warnings (runs wrong) with the exact corrected line.

### 🐛 git-bisect

**Input:** a known-good ref, a known-bad ref, and a test command.

1. **Validates the setup**: both refs resolve, no bisect already in progress (refuses to clobber one).
2. **Generates a runner script** that wraps the user's test into the bisect exit-code contract: `0` = good, `1–124/126/127` = bad, `125` = skip (build broken → can't test this commit).
3. **Runs `git bisect start <bad> <good>`** then `git bisect run <runner>` — git checks out the midpoint commit, runs the test, halves the range. O(log n): 200 commits ≈ 8 test runs.
4. **Handles failure states**: unrunnable commits return 125 so they're skipped instead of misclassified; if the boundary stays ambiguous, `git bisect visualize` lists the remaining candidates.
5. **Always resets** via trap on exit (`git bisect reset`) — unless `--keep` is passed for inspection — so the repo never stays on a detached HEAD.
6. **Delivers**: the first bad commit (hash + subject + author), the diff that caused it, and the bisect log as proof.

### ♿ a11y-audit

**Input:** a URL or component.

1. **Automated pass**: runs axe-core with `--tags wcag2a,wcag2aa,wcag22aa` (browser) or inspects the HTML source directly. Filters out best-practice noise — only WCAG criteria count.
2. **Groups violations by rule, not by element**: 23× `button-name` = one root cause (the button component), not 23 findings.
3. **Manual pass — the ~60% automation can't see**, in order:
   - keyboard-only walk: tab order, visible focus, keyboard traps, skip link
   - heading outline: exactly one `h1`, no level skips
   - labels/alt/icon-button names (a11y name must contain the visible label — criterion 2.5.3)
   - contrast computed per pair (4.5:1 normal text, 3:1 large/UI)
   - reflow at 320px + 200% zoom
   - color-only cues desaturated and re-read
4. **Maps every finding to its criterion** using `references/axe-rules-map.md` (rule → WCAG ID → fix) and `references/wcag-22-aa.md` (testable checklist).
5. **Delivers**: severity-ordered findings, each with all four parts: criterion, location, measured ratio, exact code fix.

### 🎨 color-palette

**Input:** a brand hex (or "make a palette"), target (light/dark), and context.

1. **Derives roles from the brand color**: primary, hover, subtle, then tinted neutrals (same hue family — never dead `#808080` grays), then semantic success/warning/danger on the same saturation rhythm.
2. **Computes real WCAG ratios** with `scripts/check-contrast.py`: sRGB → linear → relative luminance → `(L1+0.05)/(L2+0.05)`. `--pair` checks one combination; `--palette` sweeps all pairs conservatively.
3. **Applies the thresholds**: 4.5:1 text, 3:1 large text and UI components. Flags the classic killers (`#999` on white = 2.85:1 = fail) and white-on-color traps (white text needs a background darker than ~`#767676` luminance; yellow never works).
4. **Builds dark mode as a second pass** — not an inversion: background `#121212` (not black), text `#e5e7eb` (not white), brand colors lightened ~10–15%, then every pair re-validated against the new surface.
5. **Delivers**: role → hex table for both modes, the contrast report with pass/fail per pair, CSS custom properties, and any failed pair replaced and re-checked.

### 🇪🇸 spanish-content

**Input:** text to write/translate + target audience (or an assumption: Neutral LatAm).

1. **Chooses the variant first** (never mid-document): Neutral LatAm default, es-ES, México, Argentina/Uruguay voseo (`vos tenés`, not `tú tienes`), Colombia (`usted` even when close). The variant decides vocabulary: `computadora`/`ordenador`, `celular`/`móvil`, `carro`/`coche`.
2. **Sets the register**: consumer UI = `tú` imperative (`Conecta tu banco`), enterprise/B2B/health = `usted` (`Conecte su empresa`), AR/UY = voseo throughout.
3. **Writes with the mechanics checklist**: mandatory `¿`/`¡`, accent-pass on `sí/si`, `qué/que`, `él/el`, `mí/mi`, active voice, personal `a`, no English-style progressive (`estoy haciendo` → `hago`).
4. **Strips translation artifacts and dangerous calques**: `chequear` → `revisar`, `online` → `en línea`, `coger` → `tomar` (neutral everywhere), no literal idioms.
5. **Applies format formulas** from `references/copywriting-es.md`: landing hero (benefit + no-friction CTA), 1–3 word CTAs, error messages (what happened + how to fix), empty states, email structure, UI string tables.
6. **Delivers**: the copy with a stated variant/register, plus a key→string table ready for i18n wiring.

## Layout

```
<skill>/
├── SKILL.md          # procedure + trigger-rich description (what the agent loads)
├── references/       # tables of truth: checklists, syntax, mappings
└── scripts/          # executable helpers (bash / python3, no exotic deps)
```

## Scripts

| Script | Requires | Purpose |
|---|---|---|
| `regex-master/scripts/test-regex.sh` | bash + node/python/pcre/go | Run a regex against must-match / must-not-match cases |
| `dns-doctor/scripts/dns-check.sh` | bash + dig | Full DNS health sweep with mail-auth checks |
| `cron-doctor/scripts/cron-lint.sh` | bash | Validate crontab lines: ranges, `%` traps, overlap, DST |
| `git-bisect/scripts/bisect-auto.sh` | bash + git | One-command bisect with the exit-code contract and auto-reset |
| `color-palette/scripts/check-contrast.py` | python3 | WCAG contrast validation for pairs and full palettes |

Dependency-light by design: `bash`, `git`, `dig`, `python3` — nothing to `npm install`.

## Verify before using

```bash
# frontmatter parses (should print ✓ for each)
npx skills add ./regex-master -y

# lint a known-bad crontab line (should FAIL)
./cron-doctor/scripts/cron-lint.sh "99 * * * * /bin/true"

# contrast math (4.54:1 → PASS, 2.85:1 → FAIL)
python3 color-palette/scripts/check-contrast.py "#767676" "#ffffff"
```

## License

MIT — use, modify, and redistribute freely.
