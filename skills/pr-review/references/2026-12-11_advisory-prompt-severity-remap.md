---
class: principle
---

# State an advisory gate's enforcement level in every verifier brief

- **Rule:** When the diff is the prompt or policy file of an advisory check (an LLM review prompt, a non-blocking
  policy), each verifier brief states the gate is advisory and the bar: `concern` only if a real failure would go
  entirely unreported. A hypothetical model misreading of the wording is a `suggestion`.
- **Why:** On a prompt-only change, the adversarial pass returned `blocked` with a dozen concerns. Skeptics refuted the
  lone blocker (it misread a process note in the PR description as contradicting the rule) and graded the rest as
  wording ambiguities. Refute-style reviewers treat a possible misreading of prompt text as a security hole; briefs
  that carried the enforcement level produced calibrated severities. The existing re-map rules fired correctly, so this
  extends them rather than escalating.
- **Where:** [`wk-pr-review`](../README.md) → Phase 3, "Verifier severity is a draft" preconditions bullet.

## Not promoted to SKILL.md (one-off mechanics)

- **Cluster skeptics by anchor line:** with many findings, group them by anchor line and give one skeptic each cluster,
  so the run stays inside the agent budget.
- **No-anchor items go in the body:** PR-description mismatches and stale out-of-diff tallies have no diff line; they
  already route to the body under Phase 4 "valid positions" and the Phase 5 change-wide-concern allowance.
