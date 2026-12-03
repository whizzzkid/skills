---
skill: wk-git
date: 2026-12-03
type: correction
severity: medium
verified-against-source: yes
---

`git stash list` against a bare git dir errors out, and that error was misread as "no stash".

**What happened:** To check that an old bare-repo dotfiles setup had nothing in progress, the agent ran
`git --git-dir=<bare> stash list`. It failed with `fatal: this operation must be run in a work tree`, and the agent
reported "no stash". A later `git --git-dir=<bare> rev-parse -q --verify refs/stash` found four stashes, months old.

**Root cause:** `git stash` needs a work tree. A bare git dir used with a `--work-tree` has none unless you pass one,
so the command exits 128 before it looks at any refs. The agent read the empty output and ignored the exit code.

**Suggested fix:**

- To check a bare git dir for stashes, use `git --git-dir=<dir> rev-parse -q --verify refs/stash`, which needs no work
  tree. Or pass `--work-tree=<dir>` to `stash list`.
- Treat a non-zero exit from a state check as "unknown", never as "clean".
- A "nothing in progress" check covers: unpushed commits on every branch, `refs/stash`, in-progress
  merge/rebase/cherry-pick/bisect markers in the git dir, and uncommitted tracked changes.
