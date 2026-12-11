---
class: principle
---

# Shared stateful resources are off-limits to reviewers

**Rule** — every reviewer brief (subagent, skeptic) names the stateful resources the checkout shares with other
checkouts or sessions (database server, containers, caches, queues) and forbids destructive commands on them (drop,
reset, purge, truncate, prune). Any schema or data command runs only against a per-review database whose name is first
proven from the environment's resolved config. The orchestrator's own playground runs obey the same ban.

**Why** — a brief scoped "read-only on the checkout" says nothing about a server the checkout shares. A reviewer ran a
drop expecting a database-name override to target a scratch database; the test environment hardcoded its name, so the
override was ignored and the shared test database another worktree used was dropped.

**Where** — `SKILL.md` → Step 3 (brief bullet) and Step 5 (playground scope).
