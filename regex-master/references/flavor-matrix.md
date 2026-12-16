# Regex Flavor Matrix

## Quick selector

| If the code lives in... | Use flavor | Notes |
|---|---|---|
| Browser JS, Node.js | ECMAScript (ES2018+) | Lookbehind OK since Node 8.3 / all modern browsers |
| Python 3 | `re` module | Switch to `regex` module only if you need fuzzy matching |
| PHP, Perl, Ruby, R | PCRE / Oniguruma | Richest feature set |
| Go | `regexp` (RE2) | **No lookahead, no backreferences** |
| Rust | `regex` crate | **No lookahead, no backreferences**; Unicode by default |
| Java / Kotlin / Android | `java.util.regex` | Possessive quantifiers, atomic groups; `\\` in string literals |
| Swift / iOS | ICU (NSRegularExpression) | Lookbehind limited to fixed width |
| PostgreSQL / MySQL / SQLite | engine-specific | Postgres = advanced; MySQL = POSIX-ish, no `\d` |
| WAF / grep / awk | POSIX ERE/BRE | Minimal: no `\d`, use `[0-9]` |

## Feature differences that actually break code

### Backreferences — not everywhere
```regex
\b(\w+)\s+\1\b   # repeated word: "the the"
```
Works: JS, Python, PCRE, Java, .NET, ICU.
**Fails:** Go, Rust, RE2 — needs a manual two-pass approach.

### Lookahead / lookbehind — not everywhere
```regex
foo(?=bar)      # foo only when followed by bar
(?<=\$\d+)      # lookbehind: only after a dollar amount
```
Works: JS (lookbehind since ES2018), Python, PCRE, Java, .NET.
**Fails:** Go, Rust, RE2, POSIX.

### Named group syntax
```js
(?<year>\d{4})        // JS, PCRE2, Java 7+, .NET, Rust, Go (?P<...> also works)
(?P<year>\d{4})       // Python, PCRE2, Go, Rust
```
Java pre-7 and .NET use `(?<year>...)` — .NET also accepts `(?<name>...)` only.

### `\d`, `\w`, `\s` Unicode behavior
- **Python 3, Rust, JS with `/u` flag**: Unicode-aware → `\w` matches `ñ`, `日`
- **Go**: ASCII by default — `\w` = `[0-9A-Za-z_]` only
- **JS without `/u`**: `\w` is ASCII-only
- **PCRE**: depends on `u`/`PCRE2_UCP` flags

Consequence: `^\w+$` on `"héllo"` passes in Python, fails in Go.

### Word boundaries `\b`
- Unicode engines: boundary uses Unicode word characters
- ASCII engines: `ñ` is NOT a word character → `\b` fires in the middle of `español`

### Dot `.` and newlines
- Default: `.` does not match `\n` in every major engine
- JS `/s` flag (dotall), Python `re.S`, PCRE `s` flag: `.` matches `\n`

### Line anchors `^` `$`
- Default: match string start/end (not line boundaries) in JS, Python, PCRE, Go, Rust
- Multiline flag (`/m`, `re.M`, `m`): `^`/`$` match at each line
- Python `$` also matches just before a trailing newline (POSIX-ish quirk)

### Case-insensitive + Unicode
- JS: `/iu` — `i` alone is case-folding without full Unicode case tables
- Python: `re.IGNORECASE` handles `İ`/`i` specially
- Go: `(?i)` works; ASCII-only without `(?iU)` considerations

## Delimiter and escaping notes

| Context | Delimiter | Escape `\d` as |
|---|---|---|
| JS literal | `/.../ ` | `/\\d/` inside a string built with `new RegExp("\\d")` |
| Python raw string | `r"..."` | `r"\d"` — always use `r""` |
| PHP | `~...~ ` (choose unused) | `"\\d"` in double quotes, `'\\d'` in single |
| Java string | `"..."` | `"\\d"` — double backslash mandatory |
| Go raw string | `` `...` `` | `` `\d` `` |
| sed / awk | `/.../ ` | `\\d` does **not** work — POSIX has no `\d` |
