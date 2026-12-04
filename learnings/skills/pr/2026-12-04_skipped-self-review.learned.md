---
skill: wk-pr
date: 2026-12-04
type: gap
severity: medium
verified-against-source: n/a
---

PR lifecycle ended at CI green without self-review or adversarial-review dispatch.

**What happened:** Two small PRs were opened, readied, and CI-checked, but the mandated self-review draft and adversarial review were never invoked; the omission was only disclosed in the final message.

**Root cause:** Step 3 item 2 was treated as optional for tiny diffs despite the no-size-exemption rule.

**Suggested fix:** Add a pre-ready checklist line that blocks gh pr ready until self-review has been invoked, regardless of diff size.
