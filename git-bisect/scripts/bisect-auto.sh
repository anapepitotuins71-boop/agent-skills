#!/usr/bin/env bash
# bisect-auto.sh — one-command regression hunt with git bisect.
#
# Usage:
#   bisect-auto.sh --bad HEAD --good <ref> --test <command>
#   bisect-auto.sh --bad HEAD --good v1.2.0 --test "./check.sh"
#   bisect-auto.sh --bad HEAD --good v1.2.0 --test "pytest tests/x.py -q" --first-parent
#
# The test command MUST exit 0 = good, non-zero = bad.
# Exit 125 = skip (build impossible at this commit).
# This wrapper maps a plain command to that contract and always resets bisect.
#
# Flags:
#   --bad <ref>        known-bad commit (default HEAD)
#   --good <ref>       known-good commit (required)
#   --test "<cmd>"     test command (required)
#   --first-parent     walk only first-parent history (linear view)
#   --keep             don't run `git bisect reset` on exit (for inspection)
#   --verbose          show every checkout as it happens

set -uo pipefail

BAD="HEAD"
GOOD=""
TEST=""
FIRST_PARENT=""
KEEP=false
VERBOSE=false

while [ $# -gt 0 ]; do
  case "$1" in
    --bad)         BAD="$2"; shift 2 ;;
    --good)        GOOD="$2"; shift 2 ;;
    --test)        TEST="$2"; shift 2 ;;
    --first-parent) FIRST_PARENT="--first-parent"; shift ;;
    --keep)        KEEP=true; shift ;;
    --verbose)     VERBOSE=true; shift ;;
    -h|--help)     sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$GOOD" ] || [ -z "$TEST" ]; then
  echo "ERROR: --good and --test are required. See --help." >&2
  exit 2
fi

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "ERROR: not inside a git repository." >&2
  exit 2
fi

# Refuse to start if already bisecting
if [ -e "$(git rev-parse --git-dir)/BISECT_START" ]; then
  echo "ERROR: a bisect is already in progress. Finish it first:" >&2
  echo "  git bisect log   # inspect" >&2
  echo "  git bisect reset # abort" >&2
  exit 2
fi

# Sanity: both refs must resolve
for r in "$BAD" "$GOOD"; do
  if ! git rev-parse --verify --quiet "$r^{commit}" >/dev/null; then
    echo "ERROR: cannot resolve ref '$r'" >&2
    exit 2
  fi
done

WORKDIR="$(mktemp -d)"
RUNNER="$WORKDIR/bisect-test.sh"

cat > "$RUNNER" <<EOF
#!/usr/bin/env bash
set -uo pipefail
if [ "$VERBOSE" = true ]; then
  echo ">>> testing \$(git rev-parse --short HEAD) \$(git log -1 --format=%s)" >&2
fi
( $TEST )
rc=\$?
# 0 -> good, 125 stays 125 (skip), anything else -> bad
if [ \$rc -eq 0 ]; then exit 0; fi
if [ \$rc -eq 125 ]; then exit 125; fi
exit 1
EOF
chmod +x "$RUNNER"

cleanup() {
  if [ "$KEEP" = true ]; then
    echo
    echo "--keep set: leaving repo in bisect state. Run 'git bisect reset' when done."
  else
    git bisect reset >/dev/null 2>&1
  fi
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

echo "bisect: bad=$BAD  good=$GOOD"
echo "bisect: test=$TEST"
echo

# shellcheck disable=SC2086
git bisect start "$BAD" "$GOOD" $FIRST_PARENT || exit 1

if ! git bisect run "$RUNNER"; then
  echo
  echo "Bisect finished with an issue — inspect with: git bisect visualize"
  exit 1
fi

echo
echo "Search complete (repo auto-reset by this script unless --keep)."
