---
class: principle
---

**Rule** — Verify an atomic stack against a freshly pinned default, including upgrades from populated base state.

**Why** — Layer checks can all pass against older parents. Loading a schema can also mark an unapplied migration
as complete, making a successful upgrade run a no-op.

**Where** — Phase 1, claims and combined-tree checks.
