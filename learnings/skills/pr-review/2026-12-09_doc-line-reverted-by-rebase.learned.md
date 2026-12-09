---
skill: wk-pr-review
date: 2026-12-09
type: pattern
severity: medium
verified-against-source: yes
---

Run `git log -S` on every changed doc sentence to catch a sentence that a stale rebase brought back.

**What happened:** The user asked the review to focus on install file permissions, and a container replay cleared
them. The only blocker turned up somewhere else: a long-lived branch rewrote a README sentence back to wording that an
already-merged PR had removed on purpose. The restored sentence claimed a security control (an IAM restriction) that
does not exist.

**Root cause:** The branch's hunk looked like an ordinary edit. Only `git log -S '<phrase>' -- <file>` showed the
add → remove → re-add history, and the IAM source confirmed the claim was false.

**Suggested fix:** In Phase 1 claims, when a long-lived branch's hunk changes an existing doc sentence about a guard or
permission, run `git log -S` on the old and new phrases. A phrase that base deliberately removed and the branch
re-adds is a regression, so check it against the source of truth for the control it describes.
