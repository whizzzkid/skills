---
skill: wk-self-review
date: 2026-12-04
type: correction
severity: medium
verified-against-source: n/a
---

The user wants self-review notes submitted as a COMMENT review, never left pending.

**What happened:** Self-review notes were staged as pending reviews on four stacked PRs (event omitted), per the skill's
"always pending" rule. The user asked for all of them to be posted and said self-reviews should never be kept
pending.

**Root cause:** The skill's HARD RULE treats GitHub's Submit button as the human checkpoint. For this user, pending
drafts are invisible to reviewers and become chores they have to clear by hand, so the rule works against them.

**Suggested fix:** Change the HARD RULE: create the self-review with `"event": "COMMENT"` so it posts immediately.
Keep using the `/pulls/{n}/reviews` endpoint so the notes arrive as a single review, not as separate comments. Drop
the Step 4.5 merge-gate submission and the hand-off "N comments still pending" flag.
