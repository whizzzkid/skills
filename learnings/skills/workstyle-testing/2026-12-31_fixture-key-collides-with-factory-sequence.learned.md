---
skill: wk-workstyle-testing
date: 2026-12-31
type: correction
severity: medium
verified-against-source: yes
---

A hard-coded unique key equal to a factory's first sequence value made specs pass or fail by run order.

**What happened:** A spec used a literal key that the factory also generates first. The full suite usually passed because earlier specs had advanced the sequence. Running the example alone failed every time.

**Root cause:** Factory sequences are process-wide, so the collision depends on how many records were built before.

**Suggested fix:** Use a literal the factory's format cannot produce, and run each new example alone as well as in several fixed random orders before pushing.
