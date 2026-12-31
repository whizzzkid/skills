---
class: principle
---

**Rule** — Generate the staged schema from a fresh migration replay after any other task that can rewrite it.
Check the staged changes against the migration intent, including changes to existing objects.

**Why** — A development database can retain an older constraint after a migration is edited. A later dump
can replace an already reviewed file even when the migration version still matches.

**Where** — Phase 2, before staging. Do not assume every database preparation command writes a dump or
that migrations can only add objects.
