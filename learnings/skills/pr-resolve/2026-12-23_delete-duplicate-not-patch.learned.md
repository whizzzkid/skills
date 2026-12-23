---
skill: wk-pr-resolve
date: 2026-12-23
type: correction
severity: high
verified-against-source: n/a
---

Many findings about one duplicate of existing logic mean the duplicate should be deleted, not patched.

**What happened:** Most findings said that a new module disagreed with the rules it described. Each was fixed
separately, with extra branches, a shared fixture and a test to keep two languages in sync. The PR grew by about 300
lines, and the bot reviewer then found new problems of the same kind. Deleting the module removed the whole class.

**Root cause:** Triage is per comment, so a shared cause is never named. Nothing tracks whether a fix round is making
the PR larger.

**Suggested fix:**
- Step 4: group findings by root cause before suggesting fixes. When a group is "copy X disagrees with source Y", the
  first option is to delete X.
- Before Step 6, estimate the net line change. If fixes grow an already large PR, stop and offer the smaller design.
- A second bot round with findings of the same kind triggers a design check, not another round of patches.
- Report lines before and after in the final summary.
