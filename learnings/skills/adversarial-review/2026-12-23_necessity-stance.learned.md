---
skill: wk-adversarial-review
date: 2026-12-23
type: gap
severity: high
verified-against-source: n/a
---

No reviewer was asked whether the change should exist at its size, so none of them said it should not.

**What happened:** Five finder agents and five verifiers examined an over-built change. They confirmed many real
defects and never reported that the design itself was unnecessary.

**Root cause:** The finder briefs covered correctness and claims. None included the original request or asked for a
simpler design, and reviewers answer the question they are given.

**Suggested fix:**
- Add a necessity stance: give one agent the original request and the diff, but not the PR description's rationale.
  Ask for the smallest design that meets the request, its estimated size, and what each extra part buys.
- Run that stance first. If the smaller design is viable, return it before spending agents on line-level defects.
- Report clusters of findings that share a structural cause as one design finding.
