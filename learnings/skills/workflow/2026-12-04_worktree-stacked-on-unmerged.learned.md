---
skill: wk-workflow
date: 2026-12-04
type: gap
severity: medium
verified-against-source: n/a
---

The Phase 2 branch pre-flight checks the branch name but not whether its base already holds unmerged commits.

**What happened:** The task branch had been cut in a worktree from a local feature branch, not from `origin/<default>`.
It carried an open PR's commit. The problem only surfaced at `wk-pr` base detection. Fixing it there needed a rebase,
a conflict resolution in a file the unmerged commit had rewritten, and a force-push. The README edit was dropped because
its anchor existed only in the unmerged commit.

**Root cause:** The branch pre-flight verifies `HEAD` matches the intended branch. It does not compare
`git log origin/<default>..HEAD` against the commits the task itself will produce.

**Suggested fix:** In the Phase 2 branch pre-flight, run `git log --oneline origin/<default>..HEAD` before the first
edit. Any pre-existing commit means the branch is stacked on someone else's work. Ask whether to stack or rebase onto
`origin/<default>` before editing, so that edits anchor to the real base.
