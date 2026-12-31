---
skill: wk-pr-resolve
date: 2026-12-31
type: correction
severity: high
verified-against-source: yes
---

A concurrency finding refuted by reading code was real; forcing the race on the real database proved it.

**What happened:** A review bot reported that an error-swallowing helper called inside a lock's transaction would hide a
deadlock and let the rest of the block run without the lock. It was dismissed from a code reading. The bot raised it
again, the user asked for a fix, and a two-connection spec reproduced it on the first run.

**Root cause:** The dismissal reasoned about the framework's transaction handling instead of driving it. A database
deadlock rolls back the whole transaction on the server, which a rescue inside the block cannot see.

**Suggested fix:** Require a real multi-connection reproduction before refuting any lock, deadlock or transaction
finding; without one, label it unverified, never refuted. Also flag any error-swallowing helper called inside a lock or
transaction, and move it outside unless the decision depends on it.
