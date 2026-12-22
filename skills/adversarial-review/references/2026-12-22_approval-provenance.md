---
class: principle
---

**Rule** — Enumerate approval paths, compare their inputs with the gate's, and require review evidence tied to
the decision and revision. Pair each mutant with a passing no-op control and verify test selection in both.

**Why** — An automatic pass can share the reviewer's identity and revision. Likewise, a successful test command
can mean that no examples ran. Verify the work behind each signal.

**Where** — Adversarial brief and playground validation.
