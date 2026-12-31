---
class: principle
---

**Rule** — Force contention on independent connections. Check the protected outcome and prove the probe detects
a broken implementation. Without that evidence, keep the finding unverified.

**Why** — A helper can catch an error after the database has rolled back the transaction and released its locks.
Reading the enclosing block alone cannot prove protection survived.

**Where** — Step 4, before recommending dismissal or reusing a prior decision.
