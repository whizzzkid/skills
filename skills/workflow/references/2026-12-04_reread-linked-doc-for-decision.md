---
class: principle
date: 2026-12-04
severity: medium
---

# Re-read a linked doc for the decision before asking

**Rule** — Before posing a choice question, re-read each user-linked doc for the rule that decides it — not only the
shape it was first fetched for — and check the data that rule names (status flags, membership). Propose the derived
answer; ask only to confirm it.

**Why** — A linked guide was fetched but searched only for a file shape; the decision rule it also stated went
unread, so the user got a multiple-choice question the guide already answered and had to prompt "what does this
suggest?". The existing "never ask what your inputs answer" rule enumerated where to look (plan, merged PRs, tracked
config) but not that an already-fetched artifact must be re-read per decision. Querying the data the guide pointed at
then gave an unambiguous answer.

**Where** — `skills/workflow/SKILL.md` → Autonomy Rules → the "never ask what your inputs answer" bullet.

## Escalation record

- Re-violation of the "never ask what your inputs answer" bullet, installed since 2026-08-27 (before the report) → one
  notch: baseline → `**Important:**`, plus the missing re-read clause (`partial`).
- The retrospect's "What worked" bullet records the repair after the user's prompt, not the rule firing beforehand, so
  it does not block escalation.

## Byte ledger

- Body 22900 (entry) + 209 (label and clause) − 0 reclaim = 23109 projected, under 24576.
