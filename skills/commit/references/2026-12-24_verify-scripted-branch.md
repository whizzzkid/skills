---
class: principle
---

**Rule** — Check branch availability before creation, handle switch errors explicitly and verify the active branch.

**Why** — A failed switch can leave a valid checkout for the wrong task. A staged-path check cannot detect that.

**Where** — Staging discipline, before a scripted commit series.
