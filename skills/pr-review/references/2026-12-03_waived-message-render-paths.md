---
class: principle
---

# Check a reworded message on every branch that renders it

- **Rule** — When a PR rewords or relaxes a shown message (a headline, warning, or severity such as "doesn't block"),
  list every branch that renders that message or the finding behind it — incomplete-coverage, muted, collapsed, and
  error variants — and test the PR's claim on each before posting. One branch still showing the old wording or
  contradicting the new one refutes the claim.
- **Why** — In the reported review, a relaxed "this is waived" headline also appeared under an incomplete-coverage
  warning and above a "muted findings blocking approval" section. Neither the review nor the implementation traced
  those alternative branches; a bot and an adversarial subagent caught both after the PR was published.
- **Where** — `SKILL.md` Phase 3, the bullet after the shared-file consumer check (runs in every mode).
