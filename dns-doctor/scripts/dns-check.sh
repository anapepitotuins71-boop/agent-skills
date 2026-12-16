#!/usr/bin/env bash
# dns-check.sh — one-command DNS health sweep.
#
# Usage: dns-check.sh <domain> [resolver]
#   e.g. dns-check.sh example.com
#        dns-check.sh example.com 8.8.8.8
#
# Requires: dig (bind-utils / dnsutils). Exits 0 always — it's a report,
# not a gate. Sections that fail to query are marked UNKNOWN.

set -uo pipefail

DOMAIN="${1:-}"
RESOLVER="${2:-}"

if [ -z "$DOMAIN" ]; then
  echo "Usage: dns-check.sh <domain> [resolver]" >&2
  exit 2
fi

if ! command -v dig >/dev/null 2>&1; then
  echo "ERROR: dig not found. Install dnsutils (Debian/Ubuntu) or bind-utils (RHEL/Fedora)." >&2
  exit 3
fi

R=""
[ -n "$RESOLVER" ] && R=" @$RESOLVER"

# ---------- helpers ----------

section() { printf '\n\033[1m=== %s ===\033[0m\n' "$1"; }

q() {  # q <type> <name>  -> raw answer lines, or "NONE"
  local out
  out="$(dig +short +time=3 +tries=1 "$1" "$2"$R 2>/dev/null | grep -v '^;')"
  if [ -z "$out" ]; then echo "NONE"; else echo "$out"; fi
}

q_ttl() {  # q_ttl <type> <name> -> "TTL value"
  dig +noall +answer "$1" "$2"$R 2>/dev/null | awk '{print $2, $5}' | head -5
}

echo "DNS sweep: $DOMAIN ${RESOLVER:+(via $RESOLVER)}  — $(date -u '+%Y-%m-%d %H:%M:%SZ')"

# ---------- 1. Nameservers ----------
section "NS (delegation)"
NS="$(q NS "$DOMAIN")"
echo "$NS"
if [ "$NS" = "NONE" ]; then
  echo "  !! No NS records — delegation broken. Check the registrar."
fi

# ---------- 2. A / AAAA ----------
section "A / AAAA"
echo "A:    $(q A "$DOMAIN")"
echo "AAAA: $(q AAAA "$DOMAIN")"
for sub in www mail; do
  echo "$sub A: $(q A "$sub.$DOMAIN")"
done

# ---------- 3. CNAME chains ----------
section "CNAME chains (follow to depth 5)"
check_chain() {
  local name="$1" depth=0 cur="$1" seen=""
  while [ "$depth" -lt 5 ]; do
    local target
    target="$(q CNAME "$cur")"
    [ "$target" = "NONE" ] && return
    echo "  $cur -> $target"
    case " $seen " in
      *" $target "*) echo "  !! LOOP detected"; return ;;
    esac
    seen="$seen $target"
    cur="${target%.}"
    depth=$((depth+1))
  done
  echo "  !! chain longer than 5 hops"
}
check_chain "$DOMAIN"
check_chain "www.$DOMAIN"

# ---------- 4. MX ----------
section "MX"
MX="$(q MX "$DOMAIN")"
echo "$MX"
if [ "$MX" = "NONE" ]; then
  echo "  (no MX — OK if you send no email from this domain)"
else
  # resolve each exchange
  echo "$MX" | awk '{print $NF}' | while read -r ex; do
    ex="${ex%.}"
    [ -z "$ex" ] && continue
    printf '  %-35s A=%s\n' "$ex" "$(q A "$ex")"
  done
fi

# ---------- 5. TXT / SPF ----------
section "TXT / SPF"
SPF_COUNT=0
q TXT "$DOMAIN" | while IFS= read -r t; do
  echo "  $t"
done
SPF_COUNT="$(q TXT "$DOMAIN" | grep -c 'v=spf1' || true)"
if [ "$SPF_COUNT" -eq 0 ]; then
  echo "  !! No SPF record — mail from this domain will fail SPF"
elif [ "$SPF_COUNT" -gt 1 ]; then
  echo "  !! $SPF_COUNT SPF records found — MUST be exactly 1 (merge them)"
else
  echo "  SPF: single record OK"
fi

# ---------- 6. CAA ----------
section "CAA"
echo "$(q CAA "$DOMAIN")"

# ---------- 7. DMARC ----------
section "DMARC"
DMARC="$(q TXT "_dmarc.$DOMAIN")"
echo "$DMARC"
if [ "$DMARC" = "NONE" ]; then
  echo "  !! No DMARC record — domain is spoofable. Start with:"
  echo "     v=DMARC1; p=none; rua=mailto:dmarc@$DOMAIN"
elif echo "$DMARC" | grep -q 'p=none'; then
  echo "  note: p=none (monitoring only) — move to p=quarantine when reports look clean"
elif echo "$DMARC" | grep -q 'p=reject'; then
  echo "  DMARC: reject policy active"
else
  echo "  DMARC: quarantine policy active"
fi

# ---------- 8. DKIM (common selectors) ----------
section "DKIM (common selectors)"
DKIM_FOUND=0
for sel in google selector1 selector2 s1 s2 k1 k3 pm1 mxvault; do
  v="$(q TXT "${sel}._domainkey.$DOMAIN")"
  if [ "$v" != "NONE" ]; then
    DKIM_FOUND=1
    short="$(printf '%s' "$v" | head -c 60)"
    echo "  [$sel] $short..."
  fi
done
[ "$DKIM_FOUND" -eq 0 ] && echo "  (none of the common selectors answered — check your ESP for the real selector)"

# ---------- 9. TTLs of key records ----------
section "TTLs (propagation window after any change)"
for pair in "NS $DOMAIN" "A $DOMAIN" "TXT $DOMAIN" "MX $DOMAIN"; do
  # shellcheck disable=SC2086
  set -- $pair
  t="$(q_ttl "$1" "$2")"
  [ -n "$t" ] && echo "  $1 $2 -> $t"
done

# ---------- 10. Cross-resolver comparison ----------
if [ -z "$RESOLVER" ]; then
  section "Cross-resolver A comparison"
  for rr in 1.1.1.1 8.8.8.8 9.9.9.9; do
    printf '  %-14s %s\n' "$rr" "$(dig +short +time=3 +tries=1 A "$DOMAIN" @$rr 2>/dev/null | tr '\n' ' ')"
  done
  echo "  (differences above = propagation still in progress)"
fi

printf '\n\033[1mDone.\033[0m Interpret sections marked !! first.\n'
