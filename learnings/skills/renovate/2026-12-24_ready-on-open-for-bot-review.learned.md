---
skill: wk-renovate
date: 2026-12-24
type: correction
severity: medium
verified-against-source: no
---

Mark the combined PR ready as soon as it opens when the repo's review bot skips drafts

**What happened:** The combined PR stayed a draft while CI and the major-bump audit ran. The user had to point out that
the review bot does not review drafts, so waiting only delayed the approval.

**Root cause:** (unverified — inferred from the user's correction) Step 5 gates ready on green CI, which conflicts with
the bot-ready rule in the PR skill. CI, the audit and the bot review can all run at the same time.

**Suggested fix:** In Step 5, open the draft, post the self-review, then mark it ready at once if the repo has a review
bot that skips drafts. Keep green CI and the audit as gates on merge, not on ready.
