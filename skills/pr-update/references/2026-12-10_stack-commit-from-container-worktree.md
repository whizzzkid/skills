---
class: principle
source: learnings/skills/pr-update/2026-12-10_stack-commit-from-container-worktree.learned.md
date: 2026-12-10
severity: medium
---

# Commit every stack layer from the worktree the commit hooks are bound to

**Rule** — when commit hooks need a resource bound to one worktree (a devcontainer mounting a single path), commit
every stacked layer from that worktree: save the change as a patch, `git switch --detach` any other worktree holding
the layer, switch the bound worktree to the layer, apply, commit, merge upward. Load the layer's DB schema before
running its specs. Alternative: start the sibling worktree's own stack per `wk-devcontainer`.

**Why** — a lower-layer commit from a sibling worktree failed in pre-commit with "Dev container not found": the hook
runs the type checker through the devcontainer, which finds its container by the mounted worktree path.

**Where** — `SKILL.md` Stage 1 → *Stacked chains — work bottom-up*.
