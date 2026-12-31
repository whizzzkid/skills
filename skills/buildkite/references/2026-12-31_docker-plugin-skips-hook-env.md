---
class: principle
---

**Rule** — Verify variable delivery at the first container that reads it, including pipeline upload.

**Why** — Automatic pipeline propagation can omit custom agent hook exports. Injecting the variable directly
into a renderer test hides that omission. Check the upload configuration and the names passed to Docker.

**Where** — CI pipeline config.
