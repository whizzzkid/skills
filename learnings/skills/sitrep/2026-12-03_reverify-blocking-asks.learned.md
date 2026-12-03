---
skill: wk-sitrep
date: 2026-12-03
type: pattern
severity: low
verified-against-source: yes
---

A "waiting on you" ask from a gather agent was already satisfied minutes before compile, so it had to be dropped.

**What happened:** An agent reported a person waiting on the user's approval of a PR; a live `gh pr view` right before writing showed the user had already approved and the PR had merged. Gather results are a snapshot from the start of a multi-minute fleet run.

**Root cause:** Agents report state at their own query time; Needs attention "blocking others" items are the most time-sensitive and the most likely to be stale by compile.

**Suggested fix:** Before writing the Needs attention "blocking others / due today" group, re-read each item's live state (PR review state, thread reply) in main, never from agent output.
