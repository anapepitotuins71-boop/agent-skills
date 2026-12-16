# DNS Record Types — Quick Reference

## The records you'll actually query

| Type | Purpose | Example value | Notes |
|---|---|---|---|
| `A` | name → IPv4 | `93.184.216.34` | |
| `AAAA` | name → IPv6 | `2606:2800:220:1:248:1893:25c8:1946` | |
| `CNAME` | alias → another name | `www → example.com` | **Cannot coexist** with A/AAAA/other data at the same name |
| `CNAME` at apex | many providers allow via ALIAS/ANAME | Cloudflare flattens | Raw CNAME at apex is illegal per RFC |
| `MX` | mail routing | `10 mail.example.com` | Lower number = higher priority |
| `NS` | delegation | `ns1.cloudflare.com` | Set at registrar; changing = moving DNS hosts |
| `TXT` | arbitrary text | SPF, DMARC, verification strings | Chunked into 255-char strings, concatenated |
| `CAA` | which CAs may issue certs | `0 issue "letsencrypt.org"` | Prevents rogue cert issuance |
| `SRV` | service location | `_sip._tcp 10 5060 sip.example.com` | Used by SIP, XMPP, Teams |
| `PTR` | IP → name (reverse) | `34.216.184.193.in-addr.arpa` | Controlled by the IP owner, not you |
| `DS`/`DNSKEY` | DNSSEC signing | digest of the zone key | Misconfiguration = total resolution failure |
| `NAPTR`, `TLSA`, `SVCB/HTTPS` | specialized | | Rare; SVCB increasingly used by browsers |

## Common failure patterns

### "Record not showing up"
1. You added it at the **registrar** but DNS is hosted elsewhere (or vice versa). Ask: *where do the NS records point?* That's where edits must happen.
2. **CNAME conflict** — a CNAME can't sit next to any other record. Deleting the A record first usually fixes it.
3. **Wrong name field** — panel asks for the *host* (relative): `www` not `www.example.com`. Some panels want FQDN. Check which.
4. Still inside the provider's **propagation delay** (some panels claim "up to 30 min" even with low TTLs).

### "CNAME chain too long / loop"
```bash
dig +trace example.com          # follow the chain visually
dig +short CNAME www.example.com
# repeat on the result until you hit an A record or a cycle
```
Target should resolve in ≤ 1 hop. Loop = two records pointing at each other.

### "Apex CNAME rejected"
Use the provider's flattening feature (Cloudflare CNAME flattening, Route 53 alias, etc.) or switch to A/AAAA records.

### "MX points to a host with no A record"
```bash
dig +short A mail.example.com
```
Empty → mail is undeliverable. This happens when you set MX but forgot the A record behind it, or the CNAME target was deleted.

### "DNSSEC broken after moving DNS"
DS records at the registrar still reference the old signer → validation failures, domain "doesn't exist" for validating resolvers.
Fix: remove DS at registrar before moving, re-add after new signer is live.

## Useful dig flags

```bash
dig +short           # just the answer
dig +noall +answer   # answer section with record type and TTL
dig +trace           # full delegation walk from the root
dig +norecurse NS x  # query authoritative directly (no recursion)
dig ANY example.com  # discouraged; many servers rate-limit or refuse ANY
```

## Choosing a resolver for diagnosis

| Resolver | IP | Why use it |
|---|---|---|
| Cloudflare | `1.1.1.1` | fast, no filtering, good default |
| Google | `8.8.8.8` | largest cache, shows what most users see |
| Quad9 | `9.9.9.9` | blocks malware domains — if a domain "only fails here" it's classified |
| OpenDNS | `208.67.222.222` | another cache vantage point |
| Your registrar's NS | query directly | authoritative truth — ignores caching entirely |

Difference between these = what "propagation" actually looks like.
