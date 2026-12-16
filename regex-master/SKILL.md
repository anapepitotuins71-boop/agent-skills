---
name: regex-master
description: Build, explain, test, and optimize regular expressions. Use when the user asks to "explain this regex", "convert text to regex", "write a regex for X", "why is my regex slow", "regex not matching", "validate input with regex", or needs pattern matching for emails, URLs, log lines, or any structured text. Covers JS, Python, PCRE, Go, RE2, and Rust flavors and detects ReDoS vulnerabilities.
---

# Regex Master

Build correct regular expressions, explain existing ones, generate test cases, and catch performance traps before they ship.

## When to Use This Skill

- The user pastes a regex and asks what it does
- The user asks to match/extract/validate a specific format (emails, phones, UUIDs, IPs, log lines, URLs, dates)
- A regex "works sometimes" or is unexpectedly slow
- The user is validating input (front-end or back-end) and needs a pattern
- The user asks to convert a regex between languages/flavors

## Procedure

### 1. Pin the flavor first

Never write a pattern without knowing the engine. Differences that bite:

| Feature | JS | Python `re` | PCRE/PHP | Go `regexp` | Rust `regex` |
|---|---|---|---|---|---|
| `\d \w \s` | yes | yes | yes | yes (ASCII by default) | yes (Unicode by default) |
| Lookahead/lookbehind | yes | yes | yes | **no** | **no** |
| Backreferences | yes | yes | yes | **no** | **no** |
| Named groups `(?<n>)` | `(?<n>)` | `(?P<n>)` | `(?P<n>)` or `(?<n>)` | `(?P<n>)` | `(?P<n>)` |
| Atomic groups / possessive | no | no | yes | no | no |
| `\b` word boundary | Unicode-aware | Unicode-aware | Unicode-aware | ASCII | Unicode |

If the user didn't specify, ask — or infer from the language of the code they showed.

Full matrix: `references/flavor-matrix.md`

### 2. Build from examples, not from imagination

Before writing the pattern, collect:

1. **3–5 strings that MUST match**
2. **3–5 strings that MUST NOT match** (near-misses are the important ones)

Write the pattern against both lists. If the user only gave positives, invent near-misses yourself and confirm them.

### 3. Explain a pasted regex by decomposing it

Walk left to right, token by token, in a table:

| Token | Meaning |
|---|---|
| `^https?://` | starts with http:// or https:// |
| `([^/?#]+)` | capture group 1: host — anything except / ? # |
| `(?::(\d+))?` | optional capture group 2: port `:digits` |

Then state: **what it matches, what it captures, what it silently accepts or rejects** (the last part is what the user actually wants to know).

### 4. Test before declaring victory

Use `scripts/test-regex.sh` or verify inline:

```bash
# JS
node -e 'const r=/.../; console.log(r.test("..."))'

# Python
python3 -c 'import re; print(re.search(r"...", "..."))'
```

Always run the MUST-NOT-MATCH list too. A pattern that matches everything passes a naive test.

### 5. Check for ReDoS before shipping

Flag any of these patterns as vulnerable (see `references/redos-patterns.md`):

- **Nested quantifiers**: `(a+)+`, `(a*)*`, `(\d+)*` — catastrophic backtracking
- **Alternation with overlap**: `(a|a)+`, `(a|ab)*` — overlapping branches re-explore
- **Quantified group ending in optional**: `^(a+)+$` against a non-matching long string

Fix strategies, in order of preference:

1. **Rewrite without nesting** — `(\d+)+` → `\d+`
2. **Use atomic/possessive** — PCRE: `a++`, `(?>a+)`; Java: possessive `a*+`
3. **Bound the quantifier** — `(\d+){1,10}`
4. **Switch engine** — RE2 (Go), Rust `regex`, or RE2/J: linear-time, no backtracking at all
5. **Anchor early** — put a required literal early so the engine fails fast

### 6. Deliver

- The pattern, in the target flavor, delimited and escaped for direct paste
- The decomposition table
- The test cases (must-match and must-not-match) as runnable code
- ReDoS verdict: safe / vulnerable + fix

## Reference Files

- `references/flavor-matrix.md` — engine-by-engine feature differences
- `references/redos-patterns.md` — vulnerable pattern catalog with fixes
