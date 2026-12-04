---
skill: wk-workflow
date: 2026-12-04
type: correction
severity: medium
verified-against-source: n/a
---

Asked the user which team should parent a new catalog entity when the linked guide already answered it.

**What happened:** A multiple-choice question was posed for the parent team although the user-supplied guide stated the rule (the HR-system-driven team of the user); the user had to reply "what does this suggest?".

**Root cause:** The linked artifact was only searched for the pod YAML shape, not for the decision rules it contained.

**Suggested fix:** Before asking the user to choose, re-read the linked doc for the specific decision and the catalog data (deprecated flags, membership) and propose the answer instead of asking.
