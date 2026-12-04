---
skill: wk-sitrep
date: 2026-12-04
type: gap
severity: low
verified-against-source: n/a
---

Inbox rule "drop already-approved PRs" does not say whose approval counts.

**What happened:** Review-requested PRs approved by other reviewers (mostly automated dependency bumps) were still on the page. The run dropped them as handled, but the skill never states that an approval by someone else clears the user's own review request.

**Root cause:** The GitHub Inbox clause says "already-approved" without naming the approver; a carried line also described a PR as the user's own when the author check showed it was not.

**Suggested fix:** State that a PR with an approving decision from any reviewer drops out unless the user is a required code owner, and require the author check on every carried "your PR" line before it is rewritten.
