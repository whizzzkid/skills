---
skill: wk-pr-review
date: 2026-12-30
type: gap
severity: medium
verified-against-source: n/a
---

An `approve` request whose focus text also asks for smaller PRs collides with the approve gate's size-question rule.

**What happened:** The reviewer passed `approve` and, as a focus item, a preference for smaller changes. The gate
treats any open size question as disqualifying, so the review was held pending. The head also moved mid-review through
an empty retrigger commit, and the file-level diff between heads was empty, so findings carried over unchanged.

**Root cause:** The skill does not say whether a size preference raised by the approving user counts as an open size
question.

**Suggested fix:** In the Approve Flag section, say how a user-authored size remark combined with `approve` is treated
(ask once before the run, or post it as a non-blocking suggestion). Note that an empty delta between heads needs only
a re-anchor to the new commit id.
