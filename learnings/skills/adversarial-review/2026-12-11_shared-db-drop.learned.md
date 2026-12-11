---
skill: wk-adversarial-review
date: 2026-12-11
type: gap
severity: high
verified-against-source: yes
---

Reviewer subagents must be told which databases are shared and forbidden from drop/create commands.

**What happened:** A reviewer ran `db:drop` expecting a database-name override to target a scratch DB, but the test env hardcodes its database name, so the shared test database used by another worktree was dropped (later recreated from schema).

**Root cause:** The brief said "read-only on the checkout" but did not cover the database server shared with other checkouts.

**Suggested fix:** In the reviewer brief, list shared stateful resources (DB servers, containers) and forbid destructive commands on them (drop, reset, purge); require a per-review database name verified via the env's config before any schema command.
