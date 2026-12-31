---
skill: wk-pr-review
date: 2026-12-31
type: gap
severity: high
verified-against-source: yes
---

Before calling a stack ready to merge as one unit, merge the current default branch through every layer and re-test the top.

**What happened:** Every layer was green and reviewed, but the stack had eight conflicts with the default branch. Migrations also needed rehearsing against the new schema with existing rows in place.

**Root cause:** Per-layer CI ran against older bases, so none of it covered the state the atomic merge would produce.

**Suggested fix:** In a stack review, run `git merge-tree` of the top against the current default branch first. Rehearse migrations with only the stack's version rows removed; a plain schema load marks older-numbered migrations as applied and tests nothing.
