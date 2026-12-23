---
class: principle
---

**Rule** — Isolate every shared service at the scope of its writes. Verify worker connections before running
concurrently and restore server-wide settings before releasing exclusive access.

**Why** — Database selection protects neither external cache keys nor server-wide flags. Starting services also
does not prove that workspace hooks can discover their target.

**Where** — Parallel test shards and startup checks. Escalated the existing plain Compose warning to Important
at startup so the label check precedes the first hook.
