---
skill: wk-pr-review
date: 2026-12-31
type: pattern
severity: medium
verified-against-source: yes
---

When a PR copies an existing component, check the sibling's live data and its unkept review promises.

**What happened:** Specs and local probes passed. The two most useful findings came from the sibling instead: a
read-only query showed that the dashboard's unique count differs from the exact row count, and the sibling PR's
threads held a deferred volume cap that the copy had inherited without.

**Root cause:** The skill has no step for a PR that says it mirrors existing code. Unique-count aggregation was
confirmed as inexact by comparing it with a plain count over a window holding one send.

**Suggested fix:** For "mirrors X" claims, diff against X, read the threads on the PR that added X for deferred
follow-ups, and run a read-only query on X's production output to test any numeric claim.
