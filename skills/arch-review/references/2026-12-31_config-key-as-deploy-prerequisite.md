---
class: principle
---

**Rule** — Trace when each prerequisite takes effect. Check whether deploy or startup already needs a value
before activation. For joined streams, test new requests after completion with and without a recorded counterpart.

**Why** — A flag cannot defer earlier validation. Deduplication by item alone can suppress a legitimate new
request, and a late event can leave it unmatched.

**Where** — Step 3, lenses B and H.
