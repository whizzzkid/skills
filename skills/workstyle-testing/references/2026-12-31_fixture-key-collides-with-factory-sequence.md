---
class: principle
---

**Rule** — Use unique literals outside the factory’s output range. Run new cases alone and in seeded suite orders.

**Why** — A process-wide sequence starts fresh in isolation. Earlier examples can consume the first value,
masking a duplicate that fails reliably when the affected example runs first.

**Where** — Rules, alongside fixture helper reuse.
