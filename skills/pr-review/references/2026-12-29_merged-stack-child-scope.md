---
class: principle
---

**Rule** — Check the final diff for changes from each commit, including merged child PRs.
Compare what survives with both the PR description and any queued squash message before approval.

**Why** — Those summaries can predate a child merge, while a later revert can also shrink the scope.

**Where** — Phase 1, PR claims.
