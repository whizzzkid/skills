---
class: principle
source: learnings/skills/sitrep/2026-12-04_approved-by-others-ambiguity.learned.md
date: 2026-12-04
skill: wk-sitrep
---

# Approved means any reviewer's approval; re-check carried "your PR" labels

- **Rule:** A review-requested PR counts as approved — and drops out of the GitHub Inbox and the Stage 7 candidate
  set — when `reviewDecision` is `APPROVED`, or when the decision is empty and `latestReviews` holds an `APPROVED`
  entry from anyone. `REVIEW_REQUIRED` (for example, the user is a still-required code owner) keeps it. A carried
  line that calls a PR the user's own keeps that label only after `gh pr view --json author` confirms it; otherwise
  re-file it as a review item or drop it as not the user's.
- **Why:** The inbox clause said "already-approved" without naming the approver, so PRs approved by other reviewers
  (mostly automated dependency bumps) stayed on the page until the run judged them handled on its own. `reviewDecision`
  already folds in branch-protection and code-owner requirements, so it is the precise signal; it is empty on repos
  that require no review, which is why the `latestReviews` fallback is needed. A carried line also mislabelled a PR
  as the user's own; the Stage 2 authorship rule covered fresh agent output but not carried text.
- **Classification:** `partial` — the drop rule existed; the approver definition and the carried-label check did not.
  Not an escalation (no prior rule on whose approval counts).
- **Where:** `SKILL.md` → Stage 4 GitHub Inbox HARD RULE (new sub-bullet) and Stage 7 state read;
  [`auto-review.md`](auto-review.md) → Skip settled PRs, Open the draft; README.
