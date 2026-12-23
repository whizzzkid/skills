---
class: principle
---

**Rule** — Verify the new parent and every child patch before repeating a stack rebase.

**Why** — A changed commit ID need not mean the patch changed. A missing patch can still give a successful exit.

**Where** — Stack topology and live state; stop on missing history, changed order or local work.
