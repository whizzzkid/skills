---
class: principle
---

**Rule** — Enumerate optional settings before searching each file. Distinguish no match from a failed search.

**Why** — An unmatched shell glob can abort the command before it checks even the explicit file.
Recursive search can include unrelated settings; prefer direct entries.

**Where** — Merge Step 6 and both review permission checks.
