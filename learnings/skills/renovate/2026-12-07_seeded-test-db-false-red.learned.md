---
skill: wk-renovate
date: 2026-12-07
type: gap
severity: medium
verified-against-source: yes
---

Preparing a test DB with `db:prepare` or `db:reset` runs seeds, so count-asserting specs fail with false reds.

**What happened:** Container setup had aborted before creating the test DB. Running `db:prepare`, then `db:reset`,
under the test env loaded seed rows. 73 specs asserting exact row counts failed (expected 0, got 10). Reloading with
`db:drop db:create db:schema:load` and no seeds made the suite green.

**Root cause:** Both tasks run `db:seed` after creating the database. A schema-only load is what CI's fresh database
matches.

**Suggested fix:** In Step 4's red-gate triage, if count assertions fail en masse, check for seed or leftover rows first.
Rebuild the test DB schema-only (`db:drop db:create db:schema:load` under the test env), never with `db:prepare` or
`db:reset`.
