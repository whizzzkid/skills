---
class: principle
---

**Rule:** Verify remaining checkouts before removal. When a squash changes only history, compare the entire
reconciled tree with the tested child tree.

**Why:** Automatic conflict resolution can duplicate content. If base content changed, inspect and retest
instead of imposing equality.

**Where:** Partial stack cleanup preconditions.
