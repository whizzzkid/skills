---
class: principle
---

# Multi-PR approve: fan out pending-only reviewers, keep the gate in the parent

**Rule** — A multi-PR `approve` run dispatches one pending-only reviewer per PR. The parent owns each approve gate and
its live re-query (head, required checks, auto-merge), and submits. Every reviewer prompt lists the sibling PRs and
any claim they share, so a cross-PR claim is investigated once. After any submit error, list the PR's reviews before
retrying or reporting failure.

**Why** — Dispatched subagents never approve, so approval authority has to sit with the parent that holds the user's
literal token. Sibling PRs in one stack often repeat the same author claim; independent reviewers otherwise refute it
once each. The submit-events endpoint can return 422 after the approval was already recorded, so the error alone is
not proof of failure.

**Where** — `SKILL.md` → Approve Flag (approval-token HARD RULE) and Phase 5 (POST HARD RULE, submit-error line);
`references/posting-pending-review.md` → Submit as approval.
