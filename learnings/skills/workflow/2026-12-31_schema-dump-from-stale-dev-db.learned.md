---
skill: wk-workflow
date: 2026-12-31
type: correction
severity: high
verified-against-source: yes
---

A schema dump taken from a stale development database silently loosened an unrelated constraint.

**What happened:** The first from-scratch test migrate wrote a correct schema file. Preparing the development database afterwards (needed by a type-stub generator) dumped the schema again from an old database, changing another table's CHECK. The diff had been read before that second dump, not after, so the change was committed and the PR body claimed a from-scratch match.

**Root cause:** Every migrate or prepare command rewrites the schema file, and a long-lived development database can hold an older form of an edited migration.

**Suggested fix:** Make a from-scratch migrate in the test environment the last command before staging the schema file, then read the staged schema diff and require that it contains only the new objects and the version line.
