---
class: principle
---

**Rule** — Rerun failing source checks on the scoped dependency set before repairing code or generated files.

**Why** — Unrequested transitive upgrades and platform variants can change lint, generation or policy results.
The original log identifies a check to repeat, not necessarily a repair the combined update needs.

**Where** — Step 4, after installation and before regeneration. The single-PR stop on red remains unchanged.
