---
skill: wk-pr-review
date: 2026-12-29
type: pattern
severity: medium
verified-against-source: n/a
---

A parent PR absorbed its merged child, so its description covered only part of what would land.

**What happened:** The head carried a second commit that rewrote production behaviour. Title, body and the armed
auto-merge message described only the first change or an abandoned design.

**Root cause:** The description and squash message were written before the child merged into the branch.

**Suggested fix:** Compare per-commit file sets with the description and the queued squash message; review behaviour of
every absorbed commit and flag stale text before approval.
