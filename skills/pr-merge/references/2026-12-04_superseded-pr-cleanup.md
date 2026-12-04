---
class: principle
source: learnings/skills/pr-merge/2026-12-04_superseded-pr-cleanup.learned.md
date: 2026-12-04
skill: wk-pr-merge
---

# Step 10 cleans up every PR the merge closed

- **Rule** — After the merge, find each PR named by a closing keyword in the merged PR's body whose
  `ClosedEvent.closer` is the merged PR. Check the merged-worktree preconditions against that PR's head. Then remove
  its worktree and local branch in the same sequenced chain. Delete its remote branch only when the acting user
  authored it; otherwise name the branch and ask.
- **Why** — A superseding PR merged and auto-closed the PR it replaced through `Closes #N`. Cleanup removed only the
  merged PR's worktree and reported done. The superseded PR's worktree, which was the session CWD, and its local and
  remote branches were still there, and the user had to ask why cleanup stopped. Step 10 had been scoped to `{head}`
  only.
- **Verified** — The probe query from the reference ran against a superseded PR and returned `state: CLOSED` with
  `closer.number` equal to the merging PR. The worktree-by-branch `awk` lookup returns a path that contains a space
  intact.
- **Author gate (added)** — The learning suggested deleting the remote branch every time. This fold limits that to
  PRs the acting user authored, because a takeover's original branch can belong to someone else and the merge never
  authorized deleting it.
- **Corrected elsewhere** — README said GitHub's closing keyword works only for issues. It now says it closes PRs
  too, matching the field-verified `wk-pr` reference.
- **Where** — `SKILL.md` Steps 9–10, after the sequenced-call bullet; probe and chain in `worktree-cleanup.md`.
- **Classification** — `principle`, severity medium.
