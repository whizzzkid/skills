---
skill: wk-pr-update
date: 2026-12-10
type: gap
severity: medium
verified-against-source: yes
---

In a stacked PR whose commit hooks need a devcontainer, commit every layer from the worktree that the container mounts.

**What happened:** A commit on a lower layer from a sibling worktree failed in the pre-commit hook ("Dev container not found"), because the container mounts only one worktree.

**Root cause:** The hook runs the type checker through the devcontainer, which is bound to one worktree path.

**Suggested fix:** Save the change as a patch, detach any other worktree holding the branch (`git switch --detach`), switch the mounted worktree to the layer, apply the patch, commit, and merge upward. Load the per-layer DB schema before running specs.
