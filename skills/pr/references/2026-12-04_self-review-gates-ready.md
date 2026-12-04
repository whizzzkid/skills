---
class: principle
date: 2026-12-04
severity: medium
---

# Self-review gates `gh pr ready`

**Rule** — Never run `gh pr ready` until `wk-self-review` has run for that PR this session, at every diff size. Not
run → invoke it now, then ready; after ready, dispatch the adversarial-review gate. A skipped mandatory step is run on
discovery, never only disclosed in the hand-off.

**Why** — Two small PRs were opened, readied, and CI-checked with neither self-review nor the adversarial-review
dispatch; the omission surfaced only in the closing message. The no-size-exemption rule sat in Step 4 (after CI
green), so a flow that readied before reaching that step never met it. Placing the check at the transition the skip
crossed makes the ready call itself the gate.

**Where** — `skills/pr/SKILL.md` → Step 5 Mark Ready (new HARD RULE bullet) and Step 4 item 3.

## Escalation record

- Re-violation of Step 4 item 3, whose "No size/scope exemption" text has been installed since 2026-10-08 (before the
  report) → one notch: baseline → `**Important:**` on both the original rule and the new Step 5 gate.
- No same-session evidence that the rule fired correctly, so nothing blocked the escalation.
- The retrospect's "never disclose a skipped mandatory step only at the end" clause is folded into the same bullet.
