---
class: principle
---

**Rule** — Test each negative fixture with a known violation through the actual matcher and scoring gate.
Confirm that the intended check rejects the result, not an unrelated validation error.

**Why** — A fixture can set a limit the scored metric ignores and pass regardless of the output.

**Where** — Phase 1, PR claims.
