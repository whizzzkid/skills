---
class: principle
---

**Rule** — When count or uniqueness assertions fail en masse (expected 0, got N), check the test DB for seed or
leftover rows before blaming a dependency bump. Rebuild the test DB schema-only under the test env
(`db:drop db:create db:schema:load`, or `db:test:prepare`), never with `db:prepare` or `db:reset`.

**Why** — Container setup aborted before it created the test DB. The agent then ran `db:prepare` and later `db:reset`
under the test env. Both tasks run `db:seed` after they create a database, so seed rows loaded, and 73 count-asserting
specs failed (expected 0, got 10). A schema-only reload turned the suite green, because that matches CI's fresh,
unseeded database. `wk-devcontainer` already had this recipe in its troubleshooting table, but a dependency-update run
never loads that skill. So the triage step lives in this skill's red-gate path and points there for detail.

**Where** — `SKILL.md` → Step 4 (Verify the Combined State), red-gate triage bullets; `wk-devcontainer` troubleshooting
row now names `db:reset` alongside `db:prepare`.
