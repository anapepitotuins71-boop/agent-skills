---
name: git-bisect
description: Find the commit that broke something using git bisect. Use when the user says "find the commit that broke X", "this used to work", "bisect this regression", "when did this behavior change", "git bisect", or reports a bug that appeared at some unknown point between two known-good and known-bad commits. Automates the search with a scriptable test command.
---

# Git Bisect

Turn "it broke somewhere in the last 200 commits" into a single command that pinpoints the exact culprit.

## When to Use This Skill

- "This feature worked last week and now it doesn't"
- "Find the commit that broke the build / changed the output / introduced the bug"
- The user knows two commits: one **good** (works) and one **bad** (broken), and wants the first bad one
- A flaky behavior appeared after a merge

## Procedure

### 1. Frame the search

You need exactly three things:

1. **A reproducible test** — something that exits 0 when GOOD, non-zero when BAD
   - a unit test: `npm test -- mytest`
   - a build: `make build`
   - a one-liner: `node -e '...assertion...'`
   - even a manual check (then use `git bisect` interactively, section 4)
2. **Known good commit** — `git log --oneline` of a tag/release that worked, or `git bisect start HEAD <old-tag>`
3. **Known bad commit** — usually `HEAD`

If the test isn't reproducible, STOP — fix that first. A flaky test makes bisect lie.

### 2. Run the automated search

```bash
git bisect start HEAD v1.2.0        # HEAD = bad, v1.2.0 = good
git bisect run npm test -- mytest   # bisect drives itself
```

`bisect run` checks out each candidate, runs the command, and uses the exit code:

| Exit code | Meaning to git |
|---|---|
| 0 | good |
| 1–124, 126, 127 | bad |
| 125 | **skip** — test couldn't run (e.g. build fails for unrelated reasons) |

Wrap the test so unrunnable states return 125:

```bash
#!/usr/bin/env bash
# bisect-test.sh — exit 0 good, 1 bad, 125 skip
make build >/dev/null 2>&1 || exit 125
node -e 'require("./dist/x"); const r = require("./dist/x").f(); if (r !== 42) process.exit(1)'
```

Then: `git bisect run ./bisect-test.sh`

The script must be **deterministic** — same input, same verdict, no network, no cached state. Reset any state (databases, generated files) at the start of the script if needed.

### 3. Read the result

```
a3f19c2 is the first bad commit
commit a3f19c2
Author: ...
    feat: add caching layer
```

Then:

```bash
git show a3f19c2              # what changed
git bisect log                # full search history
git bisect visualize          # commit list walked so far
git bisect reset              # ALWAYS reset when done (you're on a detached HEAD)
```

**Don't forget `git bisect reset`** — the repo stays in detached-HEAD otherwise, and later commits look "lost".

### 4. When there's no scriptable test

Interactive bisect:
```bash
git bisect start HEAD v1.2.0
git bisect run sh -c 'make && ./run-manual-check.sh'
# or without run: git bisect good / git bisect bad / git bisect skip
#   when each checkout appears, try the thing manually
```

Skip strategy: if a commit can't even build, `git bisect skip` (or exit 125 in the script). Git will work around it but may end with "the first bad commit could be any of several" — then use `git bisect visualize` and inspect those candidates manually.

### 5. Hard cases

**The bug only appears after a merge** — bisect by default walks first-parent history mixed with merges. For a linear view:
```bash
git bisect start --first-parent HEAD v1.2.0
```
For finding which *branch* introduced it across a merge, consider `git bisect start --merge` (newer git) or test the merge's parents individually.

**Performance** — each step costs a full test run. Speed it up:
- Test only the affected area, not the whole suite: `pytest tests/test_x.py -x -q`
- Use `--first-parent` to halve the walk on busy repos
- Parallelize impossible by nature; just make the test fast

**The regression is in dependencies, not code** — if the test needs network or external services, bisect will produce noise. Pin those, or bisect `package-lock.json` / `go.sum` changes separately.

**History rewritten / shallow clone** — need full history:
```bash
git fetch --unshallow 2>/dev/null || git fetch --depth=9999999
```

### 6. Report

Always hand back:
1. **The first bad commit** (hash + subject + author)
2. **Why it's bad** — what in that diff causes the regression
3. **The bisect log** (proof the search was linear and each step was tested)
4. **The `git bisect reset` reminder**

## Reference Files

- `references/bisect-recipes.md` — ready-made wrappers for common test types (build, pytest, npm, go, cargo)
