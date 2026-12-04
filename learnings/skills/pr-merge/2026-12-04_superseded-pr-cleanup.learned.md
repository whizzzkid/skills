---
skill: wk-pr-merge
date: 2026-12-04
type: gap
severity: medium
verified-against-source: n/a
---

Step 10 cleanup must also cover the worktree and branches of every PR the merged PR superseded and closed.

**What happened:** After merging a superseding PR, cleanup removed only that PR's worktree and reported done. The
superseded PR, auto-closed by `Closes #N`, still had its worktree (the session CWD) plus local and remote branches. The
user had to ask why the cleanup stopped.

**Root cause:** Step 10 scopes cleanup to `{head}` only. Nothing tells it to look at PRs the merge closed through
closing keywords.

**Suggested fix:** In Step 10, list the PRs closed by the merge (`ClosedEvent.closer` equal to the merged PR). For
each one, apply the same preconditions: a clean tree, local `HEAD` equal to its `headRefOid`, and no open children.
Then remove its worktree and its local and remote branches in the same sequenced call.
