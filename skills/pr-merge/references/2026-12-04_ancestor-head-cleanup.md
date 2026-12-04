---
class: principle
source: learnings/skills/pr-merge/2026-12-04_ancestor-head-cleanup.learned.md
date: 2026-12-04
skill: wk-pr-merge
---

# The cleanup precondition tests "no local work lost", not SHA equality

- **Rule** — The Step 10 head precondition holds when local `HEAD` equals the merged PR's `headRefOid` or is its
  ancestor. Fetch `pull/{number}/head`, then run `git merge-base --is-ancestor HEAD {headRefOid}`. rc 0 holds,
  equality included. rc 1 means `HEAD` has commits the merged head lacks, so ask. rc ≥ 2 is an error, never a pass.
- **Why** — Someone pushed a base-branch merge commit to the PR branch from elsewhere, so local `HEAD` was behind the
  merged head. Strict equality failed and prompted, although the worktree had no unpushed work. The precondition
  exists to prove nothing local is lost, and an ancestor `HEAD` proves that just as well.
- **Not a relaxed guard** — The check still fails on any local commit missing from the merged head. It stops failing
  only for a `HEAD` the merged head already contains. The test runs against `headRefOid` and never the base: a squash
  commit on the base never has `HEAD` as an ancestor, which is why the older text said to compare SHAs.
- **Verified** — In a scratch clone, `git fetch origin "pull/<n>/head"` succeeded after the branch was deleted.
  `--is-ancestor` returned 0 for a parent against the head and for the head against itself, and 1 for the head
  against its parent.
- **Where** — `SKILL.md` Steps 9–10 precondition HARD RULE; mechanics in `worktree-cleanup.md`; README Noteworthy.
- **Classification** — `principle`, severity low. The case fires whenever a branch picks up remote-only commits
  before the merge, such as a web "update branch" or a base merge pushed from another session.
