---
class: principle
---

**Rule** — Transfer exact locked records, including constraints and checksums. Validate each stage with a no-update
lock run and compare bytes before installation. Audit the final diff independently.

**Why** — A targeted update can select versions beyond the advertised pins. A stable lock alone cannot prove the
candidate excluded unrelated changes. The reported cause of resolver churn remains unverified.

**Where** — Step 3, per-upgrade Bundler path.
