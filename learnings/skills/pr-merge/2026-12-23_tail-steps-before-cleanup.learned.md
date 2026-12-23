---
skill: wk-pr-merge
date: 2026-12-23
type: correction
severity: medium
verified-against-source: n/a
---

The merge was reported as finished while several of the skill's steps had been skipped or run out of order.

**What happened:** After the merge the agent wrote a retro entry and removed the worktree. It did not ask how to handle
two known follow-ups before cleanup, did not run the interruption scan before the retro, and did not write the closing
learning. It also merged with no recorded adversarial-review clearance for the final design, and said so only
afterwards. The user had to ask whether the remaining steps had been run.

**Root cause:** Follow-ups were listed in the summary, which looked like handling them. The scan and the closing
learning have no artifact that a later step checks. The missing clearance was treated as covered by the user's request
to merge, although the skill asks for an explicit waiver.

**Suggested fix:**
- Before cleanup, print one status line per step (done, not applicable, or skipped with a reason). Any skipped step
  blocks cleanup.
- Require an answer on each follow-up before removing the worktree. Listing them in a summary does not count.
- When no clearance exists, say so before the merge call and ask for the waiver there.
