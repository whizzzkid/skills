---
skill: wk-gh
date: 2026-12-04
type: correction
severity: low
verified-against-source: yes
---

The PR description got two attribution footers: the wk-gh footer and a host-injected attribution line.

**What happened:** The agent appended the canonical wk-gh `<sup>` footer and then the host's PR-description
attribution line to the same body. The user flagged it as inconsistent.

**Root cause:** wk-gh says a host attribution line "is not the comment footer". The agent took that to mean both lines
could appear. The skill never states that the wk-gh footer *replaces* the host line on PR descriptions.

**Suggested fix:** In Step 4, add that for PR descriptions the wk-gh footer replaces any host-injected PR attribution
line, so only one attribution block ever appears. Also extend the pre-emit gate to fail when a body has more than one
"Generated with/using" line.
