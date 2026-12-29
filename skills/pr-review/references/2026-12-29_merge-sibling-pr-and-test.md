---
class: principle
---

**Rule:** For interacting changes, check the merge result before exporting the tree. Regenerate, build and test
the combination within review limits. Keep compatibility unverified if the checks cannot run.

**Why:** Independent edits can leave generated expectations inconsistent without a textual conflict.
A rejected temporary path can also fail the harness before it exercises the change.

**Where:** Phase 1, related PR claims.
