---
skill: wk-pr-review
date: 2026-12-09
type: correction
severity: medium
verified-against-source: n/a
---

Always print the review's root comment as a markdown block in the terminal.

**What happened:** The review was posted as a pending draft. The user then asked to see its root comment as markdown,
because GitHub's newer review UI no longer saves a draft of the root comment.

**Root cause:** The user reports that the pending-review UI drops the root comment typed into the submit dialog. The
user may need to paste it back in by hand when submitting, but Phase 5 only printed the review URL.

**Suggested fix:** In Phase 5, after creating or approving a review, print the exact root comment, footer included, in
a fenced markdown block every time.
