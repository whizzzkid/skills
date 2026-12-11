---
class: principle
source: learnings/skills/pr-update/2026-12-11_partial-stack-rebase-merge-repair.learned.md
date: 2026-12-11
severity: medium
---

# Repair a partially rebased stack with merges, proven by diff equality

**Rule** — lower layers of a stack were force-pushed to rebased copies while upper layers kept merge history → merge
each rebased lower layer upward instead of force-pushing. First prove the rewrite is content-identical apart from the
base: `git diff <old-lower> <new-lower>` lists only base-side changes. Resolve add/add conflicts on files the lower
layer added with the upper side (`git checkout --ours` — in a merge, ours is the checked-out upper branch). Then prove
the merge introduced only the base delta: `diff <(git diff <old-upper> HEAD) <(git diff <old-lower> <new-lower>)` is
empty. Push as a fast-forward. Either proof fails → stop and surface. Check the PR timeline for
`HeadRefForcePushedEvent` to learn who rewrote the lower layers before acting. `gh stack` members follow Stage 2's
stack-tool rule instead.

**Why** — rebasing rewrites SHAs, so an upper branch holding the old lower commits shares no merge base with the
rebased copies; every file the lower layer introduced, and the upper layer later edited, arrives as add/add. Taking
the upper side is safe only because the rewrite changed nothing but the base; the diff-equality check turns that
assumption into evidence.

**Verification** — reproduced in a throwaway repo: lower layer adds a file, upper layer edits it, base advances,
lower layer rebased. Merging the rebased lower into the upper hit `CONFLICT (add/add)`; resolving with `--ours` made
the diff-equality check empty, and the result pushed as a fast-forward over merge history.

**Where** — `SKILL.md` Stage 1 → *Stacked chains — work bottom-up*.
