---
skill: wk-commit
date: 2026-12-24
type: correction
severity: medium
verified-against-source: yes
---

Confirm the current branch after a switch, before a scripted series of commits

**What happened:** `git switch -c` failed because the branch already existed in another worktree. The script carried on
and put a series of commits on the branch of a different open PR. They were caught before any push.

**Root cause:** The script relied on `set -e`, which did not stop it when the switch failed.

**Suggested fix:** Before the first commit, follow the switch with `|| exit 1` and check that
`git branch --show-current` equals the intended branch. Check that the branch name is free first.
