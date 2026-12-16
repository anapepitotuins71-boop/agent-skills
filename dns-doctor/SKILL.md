---
name: dns-doctor
description: Diagnose DNS resolution, propagation, and email authentication problems. Use when the user asks "why doesn't my domain resolve", "check DNS records", "is my domain propagated", "why is my email going to spam", "SPF/DKIM/DMARC check", "MX records", "CNAME chain", "TTL", or when a site is unreachable but the server is up. One-command sweep of A/AAAA/CNAME/MX/NS/TXT/CAA plus mail-auth verdict.
---

# DNS Doctor

Diagnose DNS problems end-to-end: resolution, delegation chains, propagation, TTLs, and email authentication (SPF/DKIM/DMARC).

## When to Use This Skill

- "My domain doesn't load / resolves to the wrong IP"
- "Did my DNS change propagate yet?"
- "Emails are landing in spam" / "check my SPF/DKIM/DMARC"
- "Which nameservers is this domain actually using?"
- "What's the CNAME chain behind this URL?"
- Site is down but the origin server is confirmed up

## Procedure

### 1. Run the sweep

```bash
./scripts/dns-check.sh example.com
```

It queries, in order: NS → delegation chain → A/AAAA → CNAME chain → MX → TXT (SPF) → CAA → DMARC → DKIM selectors. If `dig` is unavailable, fall back to `drill` or `nslookup` and adapt the flags.

For a specific record or record server:

```bash
dig +short NS example.com @1.1.1.1
dig +short A app.example.com @8.8.8.8
dig +trace example.com
```

### 2. Read the results in this order

| Check | Healthy | Broken means |
|---|---|---|
| NS | 2–4 authoritative NS, all answering | Delegation broken → registrar-side issue |
| `dig +trace` | ends at your NS, not a parking/registrar NS | Glue or delegation misconfigured |
| A/AAAA | IP matches your server | Wrong IP → record edited at wrong provider (apex vs www vs CDN) |
| CNAME chain | ≤ 1 CNAME, terminates in A | Loops, or CNAME at apex (illegal), or dangling target |
| MX | matches your mail provider, priorities sane | Mail bounces or goes elsewhere |
| TXT/SPF | exactly one SPF record, includes all senders | Multiple SPF = `permerror`; missing = spam folder |
| CAA | present, lists your CA | Missing is OK but worth noting |
| DMARC | `p=quarantine` or `p=reject` (p=none = monitoring only) | No record = spoofable domain |
| DKIM | selector answers with a valid `v=DKIM1; k=...` | Selector name wrong → mail fails auth |

### 3. Propagation questions

Propagation is not a global switch. Check:

```bash
# Same query, different resolvers — differences = still propagating
for r in 1.1.1.1 8.8.8.8 9.9.9.9 208.67.222.222; do
  printf '%-16s ' "$r"; dig +short A example.com @"$r"
done
```

- **Authoritative answer differs from public resolvers** → propagation in progress, wait for old TTL
- **Old TTL was 86400** → worst case a full day; you can't force it, but you can verify progress
- **All resolvers agree but user still sees old value** → local cache (OS, browser, ISP). Flush:
  - macOS: `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder`
  - Windows: `ipconfig /flushdns`
  - Linux: `sudo resolvectl flush-caches`

### 4. Email-auth diagnosis (spam complaints)

Run in this order — each step depends on the previous:

1. **SPF**: `dig +short TXT <domain>` — look for `v=spf1 ...`
   - 0 records → mail will fail SPF
   - 2+ records → permanent error, mail fails SPF (merge them into one)
   - Ends `-all` (hard fail) vs `~all` (soft fail): use `-all` only when you know every sender
   - Includes `include:` chain — verify each hop resolves; a dead include = `permerror`
2. **DKIM**: you need the selector from your ESP (Google = `google`, Microsoft = `selector1`/`selector2`, Mailchimp = `k1`, SendGrid = `s1`/`s2`). Query `dig +short TXT <selector>._domainkey.<domain>`
3. **DMARC**: `dig +short TXT _dmarc.<domain>` — start with `p=none`, inspect reports, then move to `quarantine`
4. **Alignment**: SPF passes on the envelope (Return-Path), not the From header. If they're different domains, SPF alone won't align — DMARC needs one of SPF-align or DKIM-align.

### 5. CNAME and dangling targets

A CNAME pointing at a deleted service = dangling record (takeover risk + outage).

- Target doesn't resolve at all → dangling, remove or claim the resource
- Target resolves to a provider's "not found" page → subdomain takeover candidate
- CNAME loop → `dig +trace` shows the cycle; find where the two records point at each other

### 6. Report

Structure the answer:

1. **Verdict** — healthy / degraded / broken
2. **Evidence table** — record, expected, actual, status
3. **Fix** — exact value to paste, at which provider (registrar vs DNS host vs CDN)
4. **Propagation ETA** — based on the TTL you observed

Never say "wait 24–48 hours" without checking the actual TTL — modern providers often use 300s and it resolves in minutes.

## Reference Files

- `references/record-types.md` — every record type, syntax, and common mistakes
- `references/mail-auth.md` — SPF/DKIM/DMARC decision tree with example records
