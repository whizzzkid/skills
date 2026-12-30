---
skill: wk-plan
date: 2026-12-30
type: correction
severity: low
verified-against-source: n/a
---

Feature described inside an existing flow got planned with an extra standalone subcommand too.

**What happened:** The user asked for a third choice inside an existing interactive sync review. The plan added that
choice and also a new top-level subcommand doing the same thing "for files kept earlier". The user rejected the
subcommand.

**Root cause:** The plan treated the user's working name for the feature ("X logic") as a request for a command named
X, and added a second entry point the user never described.

**Suggested fix:** In Step 2.5, when the user places a feature inside an existing flow, plan only that flow's change.
List any extra entry point (subcommand, flag, alias) as an unrequested mechanism and drop it unless the user named it.
