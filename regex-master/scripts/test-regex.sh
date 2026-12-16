#!/usr/bin/env bash
# test-regex.sh — run a regex against must-match and must-not-match lists.
#
# Usage:
#   test-regex.sh <flavor> <pattern> <file>
#
#   flavor : node | python | pcre | go
#   pattern: the regex (without delimiters)
#   file   : test cases, one per line:
#              M<string>   must match
#              N<string>   must NOT match
#            Lines starting with # are ignored.
#
# Example:
#   cat > cases.txt <<'EOF'
#   Mhttps://example.com/path
#   Mhttp://localhost:3000
#   Nftp://example.com
#   Nhttps://
#   EOF
#   ./test-regex.sh node '^https?://[^/?#]+(?::\d+)?(?:/[^?#]*)?(?:\?[^#]*)?(?:#.*)?$' cases.txt
#
# Exit code: 0 = all pass, 1 = any failure.

set -euo pipefail

if [ $# -ne 3 ]; then
  sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi

FLAVOR="$1"
PATTERN="$2"
CASES="$3"

pass=0
fail=0

run_match() {
  local subject="$1"
  case "$FLAVOR" in
    node)
      node -e '
        const r = new RegExp(process.argv[1]);
        process.exit(r.test(process.argv[2]) ? 0 : 1);
      ' "$PATTERN" "$subject"
      ;;
    python)
      python3 -c 'import re,sys; sys.exit(0 if re.search(sys.argv[1], sys.argv[2]) else 1)' "$PATTERN" "$subject"
      ;;
    pcre)
      # pcre2grep -o prints nothing when no match; -q returns 0 on match
      pcre2grep -q -e "$PATTERN" <<<"$subject"
      ;;
    go)
      # Requires a tiny helper: go run with pattern via env
      REGEX_PATTERN="$PATTERN" REGEX_SUBJECT="$subject" go run - <<'EOF'
package main

import (
	"os"
	"regexp"
)

func main() {
	r := regexp.MustCompile(os.Getenv("REGEX_PATTERN"))
	if !r.MatchString(os.Getenv("REGEX_SUBJECT")) {
		os.Exit(1)
	}
}
EOF
      ;;
    *)
      echo "Unknown flavor: $FLAVOR (use node|python|pcre|go)" >&2
      exit 2
      ;;
  esac
}

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    ''|\#*) continue ;;
  esac

  kind="${line:0:1}"
  subject="${line:1}"

  # Render literal \n in the case file as a real newline for matching
  subject="${subject//\\n/$'\n'}"

  if run_match "$subject"; then
    matched=true
  else
    matched=false
  fi

  case "$kind" in
    M)
      if [ "$matched" = true ]; then
        printf 'PASS  must-match    %s\n' "$(printf '%s' "$subject" | head -c 80)"
        pass=$((pass+1))
      else
        printf 'FAIL  must-match    %s   <-- pattern did NOT match\n' "$(printf '%s' "$subject" | head -c 80)"
        fail=$((fail+1))
      fi
      ;;
    N)
      if [ "$matched" = false ]; then
        printf 'PASS  must-not      %s\n' "$(printf '%s' "$subject" | head -c 80)"
        pass=$((pass+1))
      else
        printf 'FAIL  must-not      %s   <-- pattern WRONGLY matched\n' "$(printf '%s' "$subject" | head -c 80)"
        fail=$((fail+1))
      fi
      ;;
    *)
      echo "SKIP  unknown kind: $line" >&2
      ;;
  esac
done < "$CASES"

echo
echo "Results: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
