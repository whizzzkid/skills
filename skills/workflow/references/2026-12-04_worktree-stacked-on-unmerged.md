---
class: principle
---

# Branch pre-flight checks the base's content, not only the branch name

**Rule** — Before the first edit, after a fetch, run `git log --oneline origin/<base>..HEAD` (base = the default
branch unless the plan stacks). It must list only commits this task produced. Any other commit means the branch is
stacked on unmerged work: ask whether to stack or to rebase onto `origin/<base>` before editing, so every edit anchors
to the real base.

**Why** — A task branch cut in a worktree from a local feature branch passed the name check while carrying an open
PR's commit. The mismatch surfaced only at PR base detection, after the edits. Recovery took a rebase, a conflict in a
file the unmerged commit had rewritten, and a force-push, and one docs edit was lost because its anchor existed only in
the unmerged commit. A name check cannot see a wrong base; a commit-range check can, before anything anchors to it.

**Where** — `SKILL.md` → Phase 2 → HARD RULE — branch pre-flight before first edit (the content check follows the
name and worktree-path checks). Related: [`2026-06-03_worktree-preflight.md`](2026-06-03_worktree-preflight.md) (name
dimension), [`2026-08-24_branch-preflight-non-compliance.md`](2026-08-24_branch-preflight-non-compliance.md)
(reactive conflict diagnosis this check front-runs).
