---
class: principle
---

**Rule** — Check history depth before resolving ancestry. Give all reviewers the same verified comparison and
pre-change files, using the host when the local graph is shallow.

**Why** — A depth boundary can hide a shared ancestor. A local parent is no substitute. Reject using the base
tip as the pre-image: unrelated changes after divergence can alter it.

**Where** — Context resolution and reviewer dispatch.
