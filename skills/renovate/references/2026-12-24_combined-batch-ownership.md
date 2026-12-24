---
class: principle
---

**Rule** — Compare source PRs across active sessions and open batches. Agree on one owner before starting work.

**Why** — Parallel sessions can select different branch names for the same updates and open duplicate PRs.

**Where** — Combined branch creation and publication.

Keep the pre-push major audit: delaying it until merge risks an automated merge before the audit finishes.
Start required non-draft review immediately after self-review without waiting for CI.
