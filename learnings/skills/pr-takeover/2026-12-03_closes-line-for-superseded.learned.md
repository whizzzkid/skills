---
skill: wk-pr-takeover
date: 2026-12-03
type: correction
severity: low
verified-against-source: n/a
---

A superseding PR body needs a `Closes #<original>` line, not only a "supersedes" mention.

**What happened:** The takeover PR said "supersedes #N" under Related, and the user had to point out that the closing annotation was missing.

**Root cause:** The takeover flow notes continuation on the original PR but never says to add the closing keyword to the new body.

**Suggested fix:** When the takeover opens a new PR that replaces the original, put `Closes #<original>` in the new PR's Meta section. Also say that GitHub doesn't auto-close a PR from that keyword, so the original has to be closed on merge, either by hand or by a close-on-merge Action.
