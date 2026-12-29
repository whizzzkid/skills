---
skill: wk-pr-review
date: 2026-12-29
type: pattern
severity: low
verified-against-source: yes
---

A PR's "not checked" item can often be settled from the artifacts of a CI run the PR already cites.

**What happened:** The description listed a runtime property as unchecked while citing a production build. That
build's per-session artifacts already recorded the property, so the review supplied the missing measurement.

**Root cause:** The claims step covers assertions the author makes, not gaps the author discloses.

**Suggested fix:** In Phase 1, treat each "not checked" line as a claim to resolve: list the artifacts of every cited
CI run and look for the measurement before leaving it Unverified. Also compare a comment's stated cause of an error
with the verbatim error text recorded in linked PRs.
