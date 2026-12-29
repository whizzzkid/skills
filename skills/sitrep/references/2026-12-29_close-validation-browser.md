---
class: principle
---

**Rule** — Track ownership before validation. Close the dedicated session or just the owned tab on every exit.

**Why** — A successful render does not prove cleanup. Retries can leave extra windows; closing a shared session
can lose unrelated tabs. Escalated the existing close-before-open instruction from baseline to Important.

**Where** — Start, Stage 5, including post-commit verification.
