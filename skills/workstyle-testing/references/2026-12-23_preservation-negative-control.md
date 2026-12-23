---
class: principle
---

**Rule:** Seed and verify prior values independently of the newly written value. Defeat preservation alone
and check that the intended assertion fails.

**Why:** An acknowledgement can succeed while silently resetting earlier metadata.

**Where:** Behavioral assertions. The separate stack lesson belongs to the partial-merge cleanup checks.
