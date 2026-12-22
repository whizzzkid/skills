---
skill: wk-pr-review
date: 2026-12-22
type: pattern
severity: medium
verified-against-source: yes
---

For a PR that tunes an LLM check's prompt, trace each new rule to the stage that enforces it.

**What happened:** A focus item asked why an earlier prompt tuning had not improved accuracy. Diff review alone found
only wording gaps. Production run artifacts showed the cause: the downstream validator's closed list of drop reasons
did not include the tuned rules, so it kept nearly every finding from that check while dropping most from others.

**Root cause:** The skill's config/policy checks ask who reads a key, but not whether a later pipeline stage can
enforce or is forbidden to enforce a new prompt rule.

**Suggested fix:** For prompt or policy diffs in a multi-stage LLM pipeline: read the downstream stage's instructions,
list which new rules it can act on, and compare its drop rate for this check with other checks on randomly sampled
runs. Also split any before/after accuracy claim at the earlier change's merge time.
