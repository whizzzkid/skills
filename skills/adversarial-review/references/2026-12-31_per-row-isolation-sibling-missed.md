---
class: principle
---

**Rule** — After a partial write failure, check every per-item write loop across the diff. Trace a middle
failure through each loop and identify how skipped work resumes, if at all.

**Why** — Catching an exception outside a loop can protect the caller while abandoning later items.
A one-shot path may never revisit them, even when a similar scheduled path does.

**Where** — Step 7, sibling fixes. Raised the existing rule from baseline to Important after a file-only
search missed the same failure in another changed file.
