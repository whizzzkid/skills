---
class: principle
---

**Rule** — Trace a passing mutant through any broad exception handler before inferring a test gap.

**Why** — A crash before the expected side effect can satisfy a negative assertion. A matching test count
proves selection, not execution of the changed behavior.

**Where** — Playground validation, mutation testing.
