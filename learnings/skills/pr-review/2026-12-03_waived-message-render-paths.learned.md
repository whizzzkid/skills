---
skill: wk-pr-review
date: 2026-12-03
type: gap
severity: medium
verified-against-source: yes
---

When reviewing a messaging fix that relaxes a warning ("doesn't block"), check every render path that shows the same finding.

**What happened:** Neither the review nor the implementation noticed that the relaxed headline also showed up under the incomplete-coverage warning and above a "muted findings blocking approval" section. A bot and an adversarial subagent caught both after the PR was published.

**Root cause:** The review traced only the default render path, not the alternative branches (incomplete, muted, collapsed) that reuse the same line or finding.

**Suggested fix:** For any message-consistency change, list each branch that renders the message or the finding, and test the claim on each branch before posting.
