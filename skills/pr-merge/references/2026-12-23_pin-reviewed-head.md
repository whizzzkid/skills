---
class: principle
---

**Rule** — Bind a single-PR merge request to the commit that passed the gates. Recheck on mismatch.

**Why** — A push can land between the final state read and the merge request.

**Where** — Step 6 and the automatic merge fallback.
