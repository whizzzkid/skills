---
class: principle
---

**Rule** — Refresh auto-merge status before reporting readiness. Warn while gates remain open; ask before disabling.

**Why** — Approval can trigger a merge while a separate audit is pending. Current state alone cannot establish
who enabled automation or how a completed merge happened.

**Where** — PR resolution, pre-merge reports and mutation checks.
