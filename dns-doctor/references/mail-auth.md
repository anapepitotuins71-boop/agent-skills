# Email Authentication: SPF / DKIM / DMARC Decision Tree

Symptom → diagnosis → fix. Work top to bottom; each layer depends on the previous one.

---

## Symptom: emails go to spam or get rejected

### Step 1 — SPF

```bash
dig +short TXT example.com | grep v=spf1
```

**No record?**
```
v=spf1 include:_spf.google.com ~all
```
Replace the `include:` with your ESP's. Common includes:

| ESP | SPF include |
|---|---|
| Google Workspace | `include:_spf.google.com` |
| Microsoft 365 | `include:spf.protection.outlook.com` |
| SendGrid | `include:sendgrid.net` |
| Mailchimp | `include:servers.mcsv.net` |
| Amazon SES | `include:amazonses.com` |
| Postmark | `include:spf.mtasv.net` |
| Zoho | `include:zoho.com` |

**Two or more `v=spf1` records?** → `permerror`, mail fails. Merge into ONE line.

**More than 10 DNS lookups?** → SPF has a hard 10-lookup limit; exceeding = `permerror`.
Each `include:` and `a:`/`mx:` counts. Flatten deep chains with a static include service, or remove unused includes.

**Ends with what?**

| Ending | Meaning | When to use |
|---|---|---|
| `-all` | hard fail — reject | You know every sender; best practice once stable |
| `~all` | soft fail — spam folder | Safe default while still figuring out senders |
| `?all` | neutral — accept | Almost never appropriate |
| `+all` | accept everything | Never. Equivalent to no SPF at all. |

**SPF passes but spam still?** SPF authenticates the *envelope* sender (Return-Path). Check DMARC alignment below.

### Step 2 — DKIM

You need the **selector** — it's per-ESP and often per-tenant:

| ESP | Selector |
|---|---|
| Google Workspace | `google` |
| Microsoft 365 | `selector1`, `selector2` |
| SendGrid | `s1`, `s2` |
| Mailchimp | `k1` |
| Postmark | `pm-bcc` / `pm1`... (check your domain's records) |
| Mailgun | `k1`, `k2`, `k3` |
| Amazon SES | selector you chose when publishing the key |

```bash
dig +short TXT google._domainkey.example.com
```

Healthy answer: `v=DKIM1; k=rsa; p=MIIBIjANBg...`

| Problem | Cause | Fix |
|---|---|---|
| Empty | Wrong selector, or key never published | Get the selector from ESP dashboard; publish the TXT |
| `p=` empty | key revoked / not yet generated | Regenerate in ESP, republish |
| Works for one ESP but not another | Each ESP needs its own selector record | Add all selectors (they can coexist) |
| Rotating keys | old and new selectors must both resolve during rotation | don't delete the old one until mail flow is confirmed |

### Step 3 — DMARC

```bash
dig +short TXT _dmarc.example.com
```

**No record** → domain is spoofable; nobody is collecting failure reports.

Progression (do NOT jump straight to reject):

```
Stage 1:  v=DMARC1; p=none; rua=mailto:dmarc@example.com
          → collect reports for 1–2 weeks
Stage 2:  v=DMARC1; p=quarantine; rua=mailto:dmarc@example.com
          → failures land in spam
Stage 3:  v=DMARC1; p=reject; rua=mailto:dmarc@example.com; pct=100
          → failures rejected
```

- `pct=25` applies the policy to only 25% of messages — useful for gradual rollout
- `rua` = aggregate reports (XML, daily). `ruf` = forensic (per-message, rarely honored)
- Add `sp=` for subdomains if they behave differently from the apex

### Step 4 — Alignment (the part everyone misses)

DMARC passes only if the **From header domain** aligns with SPF (envelope) or DKIM (d= domain).

```
Envelope From: bounces@sp.example.com    (SPF authenticates THIS)
Header From:    newsletter@example.com   (DMARC checks THIS)
                  ↓
sp.example.com vs example.com → strict alignment FAILS
                                relaxed alignment (--align) SUCCEEDS (same organizational domain)
```

If your ESP uses a shared/mismatched envelope domain, **DKIM is your alignment path** — make sure the DKIM `d=` equals the From domain.

---

## Verification loop

After publishing anything:

1. Wait for TTL (check it: `dig +noall +answer TXT example.com`)
2. Re-run the dig — confirm the new value is live at 1.1.1.1 and 8.8.8.8
3. Send a real test to `check@reachability.email` or your own Gmail → "Show original" shows SPF/DKIM/DMARC results per header
4. Only then change `-all` / `p=reject`

## Record placement cheat-sheet

| Record | Where it goes |
|---|---|
| SPF (TXT on apex) | DNS host where NS points |
| DKIM TXT (`<selector>._domainkey`) | same DNS host |
| DMARC TXT (`_dmarc`) | same DNS host |
| MX | same DNS host |
| Verification TXT (Google Search Console, etc.) | same DNS host — it's just another TXT |

**Never** put SPF on a subdomain unless mail is sent from it. One SPF per name, ever.
