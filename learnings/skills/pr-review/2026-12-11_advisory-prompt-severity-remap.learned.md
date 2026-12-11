---
skill: wk-pr-review
date: 2026-12-11
type: pattern
severity: medium
verified-against-source: n/a
---

On a prompt/policy-only diff for an advisory LLM check, skeptics refuted the lone blocker and every concern re-mapped to suggestion.

**What happened:** The adversarial subagent returned "blocked" with ~12 concerns on a markdown review-prompt change. A
per-group skeptic workflow refuted the blocker (it misread a PR-description process note as contradicting the rule)
and graded the rest as wording ambiguities. Because the check is advisory, none could leak data unreported, so all
were suggestions and the approve gate passed.

**Root cause:** Refute-style reviewers treat a hypothetical model misreading of prompt text as a security hole.
Verifier prompts that said "advisory; concern only if a real leak goes entirely unreported" produced calibrated
severities.

**Suggested fix:** In Phase 3, when the diff is an LLM prompt or policy file for an advisory gate, state the gate's
enforcement level and that bar in every verifier brief. Group findings by anchor line so one skeptic covers each
cluster and the run stays inside the agent budget. Also put PR-description mismatches and stale out-of-diff tallies in
the body (they have no diff anchor).
