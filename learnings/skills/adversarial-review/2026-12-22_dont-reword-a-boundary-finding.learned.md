---
skill: wk-adversarial-review
date: 2026-12-22
type: correction
severity: high
verified-against-source: yes
---

A credential-exposure finding is fixed by isolation, not by correcting the comment that claimed it.

**What happened:** The review reported that a downloaded binary could read its parent's tokens, and rated it a suggestion. The fix only reworded the comment and cleared one variable. A second reviewer then raised the same point as a blocker, and also that no automated test covered the isolation or the download's integrity check.

**Root cause:** The severity came from the inaccurate comment, not from what the binary could newly reach. Checks done by hand were treated as coverage.

**Suggested fix:** Rate any new path from third-party code to a credential as a blocker, and require isolation plus an automated probe with a control. Turn each hand-run security check into a CI test in the same round.
