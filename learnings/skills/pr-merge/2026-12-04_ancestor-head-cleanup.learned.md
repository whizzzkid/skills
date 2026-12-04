---
skill: wk-pr-merge
date: 2026-12-04
type: gap
severity: low
verified-against-source: n/a
---

The worktree-cleanup SHA-equality precondition fails when the remote branch gained commits the local worktree never pulled.

**What happened:** Before merge, a base-branch merge commit was pushed to the PR branch from elsewhere, so local `HEAD` was behind the merged `headRefOid`. Strict equality failed even though the worktree held no unpushed work.

**Root cause:** The Step 10 precondition checks `HEAD == headRefOid`. It is meant to prove "no local work is lost", and a local `HEAD` that is an ancestor of the merged head also proves that.

**Suggested fix:** Accept `git merge-base --is-ancestor HEAD <headRefOid>` (after fetching that SHA) as satisfying the precondition, alongside equality. Keep asking only when local `HEAD` has commits missing from the merged head.
