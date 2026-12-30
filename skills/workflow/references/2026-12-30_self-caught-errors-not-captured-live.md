---
class: principle
---

**Rule:** Capture self-caught failures before recovery. Check for missed records before each commit.

**Why:** A successful retry can hide a failed gate. The priority label alone did not interrupt the retry loop.

**Where:** Phase 2 step sequence. Escalation from rung 7 to 8 adds structural checks without delaying live capture.

**Not changed:** Expected failures in deliberate negative tests are not automatically errors.
