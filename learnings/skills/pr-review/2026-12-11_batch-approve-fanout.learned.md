---
skill: wk-pr-review
date: 2026-12-11
type: pattern
severity: medium
verified-against-source: n/a
---

Multi-PR `approve` runs: fan out one pending-only reviewer per PR, keep the approve gate in the parent.

**What happened:** The user asked for `medium approve` on a cross-repo stack of four PRs. The parent dispatched one
subagent per PR with approval withheld (subagents never approve), each returning a gate verdict. The parent then
re-queried head, checks and auto-merge live and submitted each pending review as APPROVE. One submit returned HTTP 422
"Could not approve pull request review" even though listing the reviews showed it recorded as APPROVED. Two sibling
PRs in the stack shared the same author claim; each reviewer agent refuted it independently, duplicating the
investigation.

**Root cause:** The skill has no batch / multi-PR mode. It does not say how approval authority splits across
dispatched reviewers, or that sibling PRs in one stack often repeat claims. A 422 on the submit-events endpoint is not
proof the approval failed.

**Suggested fix:** Add a short multi-PR section:
1. One pending-only reviewer per PR; the parent owns the approve gate and the live re-query.
2. Give each sibling prompt the stack's other PR links and any shared claims, so a cross-PR claim is checked once.
3. After any submit error, list the PR's reviews before retrying or reporting failure.
