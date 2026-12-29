---
skill: wk-pr-review
date: 2026-12-29
type: pattern
severity: medium
verified-against-source: yes
---

A description's "nothing reports this" claim was partly refuted by a sibling emitter that reads a different input.

**What happened:** A change added a metric for a failure, saying nothing sent it to monitoring. Grepping the data field
found no other reader, but a separate emitter derived an overlapping signal from session transcripts.

**Root cause:** Absence claims are easy to check by searching for the field, which misses emitters that observe the same
event through another source.

**Suggested fix:** For "nothing reports/handles X" claims, list every emitter in the telemetry layer and check what
event each observes, not only which fields it reads.
