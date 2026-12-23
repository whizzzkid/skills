---
class: principle
---

**Rule** — Apply explicit exclusions before counting eligible updates. Show the scope and proceed on the original
batch instruction unless the user requested a checkpoint.

**Why** — Repeating the same scope question adds no evidence. Keep the major audit, build checks and exclusion of
incompatible changes; do not treat the summary as proof of compatibility.

**Where** — Discovery and the single-PR routing decision.
