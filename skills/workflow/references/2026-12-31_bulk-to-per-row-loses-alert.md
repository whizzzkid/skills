---
class: principle
---

**Rule** — **Partial writes:** test a mid-loop failure and verify that reporting covers every committed row.

**Why** — A failure can skip the summary after a loop. Retrying by the original state misses rows already
changed, so the retry cannot recover their missing alerts. Check downstream steps as well as totals.

**Where** — Phase 3: Test, when replacing a bulk write with separate transactions.
