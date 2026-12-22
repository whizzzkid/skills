---
skill: wk-adversarial-review
date: 2026-12-22
type: pattern
severity: high
verified-against-source: yes
---

A gate that trusts another system's approval must prove how that approval was earned.

**What happened:** A rule accepted a bot's approval when it was for the head commit. The bot also approves low-risk changes without reviewing them, and computes risk from slightly different inputs. A change the rule rated higher could pass with no review. The skeptic found a real merged change with this outcome, and showed that the obvious signal (a status check naming the level) is published before the review starts.

**Root cause:** The review compared identity and commit, not the condition under which the approval was issued.

**Suggested fix:** Add a hunt question: when code consumes another system's approval, list every path that emits it, compare both sides' inputs, and require evidence written with the approval itself. Also run a no-op control beside mutants; it exposed a harness that ran no tests.
