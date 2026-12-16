# Bisect Recipes — copy-paste wrappers per stack

Every recipe follows the same contract: **exit 0 = good, 1 = bad, 125 = can't test (skip)**.

## Generic skeleton

```bash
#!/usr/bin/env bash
set -uo pipefail

# 1. reset any state the test depends on
#    (db, generated files, caches)

# 2. build — if the build fails, this commit is untestable
make build >/dev/null 2>&1 || exit 125

# 3. run the actual check
./the-check >/dev/null 2>&1
rc=$?

# 4. map result to the contract
case $rc in
  0) exit 0 ;;    # good
  *) exit 1 ;;    # bad
esac
```

Run it: `git bisect start HEAD v1.0.0 && git bisect run ./bisect-test.sh`

---

## Node.js / npm

```bash
#!/usr/bin/env bash
set -uo pipefail
npm ci --silent >/dev/null 2>&1 || exit 125
npm run build >/dev/null 2>&1 || exit 125
npx jest tests/regression.test.js --silent >/dev/null 2>&1 && exit 0 || exit 1
```

Single assertion without a test framework:
```bash
#!/usr/bin/env bash
set -uo pipefail
npm ci --silent >/dev/null 2>&1 || exit 125
node -e '
  const m = require("./src/index.js");
  const out = m.transform("input");
  process.exit(out === "EXPECTED" ? 0 : 1);
' 2>/dev/null || exit 1
```

## Python / pytest

```bash
#!/usr/bin/env bash
set -uo pipefail
python3 -m venv .venv-bisect 2>/dev/null
. .venv-bisect/bin/activate
pip install -q -e . >/dev/null 2>&1 || exit 125
pytest tests/test_regression.py -x -q --no-header >/dev/null 2>&1
exit $?
```

Fast variant when deps don't change: skip reinstall, just run pytest. If an import fails because deps changed at that commit → that's a real signal or a 125; decide based on whether the import error *is* the regression.

## Go

```bash
#!/usr/bin/env bash
set -uo pipefail
go build ./... >/dev/null 2>&1 || exit 125
go test ./pkg/x/ -run TestRegression -count=1 >/dev/null 2>&1
exit $?
```
`-count=1` disables the test cache — essential, otherwise cached results poison the search.

## Rust / cargo

```bash
#!/usr/bin/env bash
set -uo pipefail
cargo build --offline >/dev/null 2>&1 || exit 125
cargo test --offline regression_test >/dev/null 2>&1
exit $?
```

## Shell / make-based projects

```bash
#!/usr/bin/env bash
set -uo pipefail
make >/dev/null 2>&1 || exit 125
make check 2>&1 | grep -q "EXPECTED_OUTPUT" || exit 1
exit 0
```

## Docker / container builds

```bash
#!/usr/bin/env bash
set -uo pipefail
docker build -q -t bisect-test . >/dev/null 2>&1 || exit 125
docker run --rm bisect-test /app/check.sh >/dev/null 2>&1
exit $?
```
Tag with `:bisect` and remove after: `docker rmi -f bisect-test >/dev/null 2>&1` in a trap.

## Binary output / diff-based checks

When the test is "output must equal a known-good file":
```bash
#!/usr/bin/env bash
set -uo pipefail
./generate > /tmp/out.txt 2>/dev/null || exit 125
diff -q /tmp/out.txt tests/golden.txt >/dev/null 2>&1 && exit 0 || exit 1
```

## Bisecting a flaky-but-reproducible timing bug

Deterministic enough? Run the check N times and require a majority:
```bash
#!/usr/bin/env bash
set -uo pipefail
bad=0
for i in 1 2 3 4 5; do
  ./timing-check || bad=$((bad+1))
done
# fail only if it fails most of the time
[ "$bad" -ge 3 ] && exit 1 || exit 0
```

## Bisecting across dependency bumps only

```bash
git bisect start HEAD v1.0.0
git bisect run sh -c 'git diff --quiet v1.0.0 HEAD -- package-lock.json && exit 125 || (npm ci && npm test)'
```
Meaning: skip commits where the lockfile is unchanged... invert the logic to taste: you usually want to *test only* commits where the lockfile changed (`exit 125` otherwise) — that's what's shown.

## Reading the result properly

```bash
git bisect log                # verifiable record of every step
git bisect visualize --oneline
git show $(git bisect view --oneline | head -1 | cut -d' ' -f1)
git bisect reset              # do this before anything else
```

`git bisect view` shows what bisect currently thinks is the first bad commit — useful mid-search.

## If bisect says "several possible first bad commits"

Means some steps were skipped (exit 125) around the boundary. Fix:
1. Make the test runnable at those commits (deps, build system drift)
2. Or inspect the candidates manually: `git bisect visualize` → test each by hand
3. Or narrow with `--first-parent` if the skipped commits are on side branches
