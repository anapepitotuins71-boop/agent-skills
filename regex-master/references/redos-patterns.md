# ReDoS (Regular Expression Denial of Service) Catalog

ReDoS happens when the engine backtracks exponentially. A 30-char string can freeze a Node/PHP/Python process for minutes.

**Rule: any pattern that processes untrusted input (URLs, user agents, form fields, log lines) must pass this check before shipping.**

## Vulnerable pattern families

### 1. Nested quantifiers — the classic

```regex
^(a+)+$        # VULNERABLE
^(a*)*$        # VULNERABLE
^(\d+)*$       # VULNERABLE
^(\w+\s?)*$    # VULNERABLE
```

Why: for input `aaaaaaaaaaaaaaaaaaaa!`, the engine tries every way to split the `a`s into inner groups before failing on `!`.

Attack string: 30× `a` + `!` → ~2^n steps.

**Fixes:**
```regex
^a+$                  # collapse the nesting
^(\d+){1,20}$         # bound repetition
^(?>a+)$              # atomic group (PCRE/Java/.NET)
^a*+                  # possessive (PCRE/Java)
```

### 2. Overlapping alternation

```regex
^(a|a)*$          # VULNERABLE — branches identical
^(a|ab)*$         # VULNERABLE — prefix overlap
^(.*a){20}$       # VULNERABLE — greedy dot re-scans
```

**Fixes:** de-duplicate branches, make them mutually exclusive, or use atomic grouping:
```regex
^(?>a|ab)*$
```

### 3. Quantified group with optional tail

```regex
^(\d+\s?)*$       # VULNERABLE against "1 2 3 4 5 6 7 8 9 x"
^([a-z]+\s*)+$    # VULNERABLE
```

**Fix:** make the separator required inside, or bound it:
```regex
^(\d+\s){0,50}\d*$
```

### 4. Greedy quantifier + overlapping suffix

```regex
^(a+)+b$                  # VULNERABLE
^(\w+)*$                  # VULNERABLE
<(\w+\s*)+>               # VULNERABLE (HTML-ish parsing)
```

### 5. Lookaround inside repetition (PCRE/JS)

```regex
^(?:a(?=a))*$     # VULNERABLE — lookahead re-evaluates per position
```

## Safe patterns — the canonical rewrites

| Vulnerable | Safe | Why |
|---|---|---|
| `(a+)+` | `a+` | nesting adds nothing |
| `(\d+)*` | `\d*` | same |
| `(\w+\s?)*` | `(?:\w+\s?){1,20}` | bounded |
| `^(a\|ab)*$` | `^(?:ab?\|a)*$` | non-overlapping (still prefer atomic) |
| `^(\d+\s?)+$` | `^\d+(?:\s\d+)*$` | separator required after first |
| `.*.*=.*` | `[^=]*=` | single pass |

## Language-specific protection

| Engine | Built-in protection | What to do |
|---|---|---|
| Go `regexp`, Rust `regex`, RE2/J | **Linear time — immune** | nothing |
| Java | Timeout via `Matcher` + interrupt | or use atomic/possessive |
| Node.js | none | add `re2` package, or rewrite |
| Python `re` | none (3.11+ has a warning for some cases) | rewrite, or use `regex` module with timeouts |
| PHP PCRE | `pcre.backtrack_limit` (default 1M) | still causes request stalls — rewrite |
| PostgreSQL SIMILAR TO / POSIX | can backtrack | rewrite |

## Quick audit checklist

1. Any `(…)+` or `(…)*` where the inner part itself ends in `+`/`*`/`?`? → vulnerable
2. Any alternation where one branch is a prefix of another, inside `*`? → vulnerable
3. Does the pattern run against attacker-controlled strings of unbounded length? → if no, risk is low; if yes, treat all of the above as release blockers
4. Can you express it without nesting? → do that first, it's usually simpler anyway

## Timing PoC (use to prove it)

```bash
# Python — shows exponential growth
python3 - <<'EOF'
import re, time
r = re.compile(r'^(a+)+$')
for n in range(18, 26):
    s = 'a'*n + '!'
    t = time.time(); r.match(s); print(n, round(time.time()-t, 4))
EOF
```

If time roughly doubles per character added → confirmed ReDoS.
