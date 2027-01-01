---
class: principle
---

# Distinguish an unresolved metric name from missing data

**Rule** — Search by suffix and app namespace separately over the full period. Confirm the published name and
query it by environment before reporting a gap.

**Why** — A client can prepend a namespace. An empty query against the source name cannot establish that reporting
stopped. Even a catalog miss only establishes that the search found no match in its window.

**Where** — Metrics → published name check. Escalated the empty-series warning from plain text to **Important:**
because the existing zero-rate check did not prevent a false missing-data claim.
