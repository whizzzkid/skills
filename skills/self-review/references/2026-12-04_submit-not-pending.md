---
class: principle
skill: wk-self-review
date: 2026-12-04
---

# Self-review posts as one submitted COMMENT review, never pending

- **Rule:** Create the self-review via `/pulls/{n}/reviews` with `"event": "COMMENT"` so it posts at once as a single
  review. Never leave it pending; never use the raw `/comments` endpoint. A pending self-review left by an earlier run
  is folded into the next `COMMENT` review and deleted; a pending draft holding the user's own notes → ask first.
- **Why:** The old HARD RULE staged self-review notes as pending drafts and treated GitHub's Submit button as the
  human checkpoint. Pending drafts are invisible to reviewers, so on a run of stacked PRs the user had to ask for every
  draft to be posted and said self-reviews should never be kept pending. The user's opt-out before the Step 3 summary
  stays the only checkpoint.
- **Where:** `SKILL.md` → HARD RULES (single `COMMENT` review), Step 3 (opt-out is the checkpoint), Step 4 (event
  field, pending-review blocker, post-hoc drift repair), *Updating an Existing Self-Review* step 0 and step 2. Step 4.5
  (merge-gate submission) and the hand-off pending flag are removed — nothing is pending to submit. `wk-pr` Step 3
  item 2 wording follows.
- **Supersedes:** the pending-only parts of `2026-05-26_always-post-no-prompt.md`,
  `2026-08-18_pending-left-unsubmitted-before-merge.md`, and `2026-11-20_flag-pending-at-handoff.md`. Their no-prompt
  and never-merge-with-unposted-notes intent still holds.
