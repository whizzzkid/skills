---
class: principle
---

**Rule** — Start required non-draft review after self-review without waiting for CI. Keep CI as a merge gate.

**Why** — A draft can delay required review. Keep the existing pre-push major audit: auto-merge can race a late audit.

**Where** — Combined PR creation, Step 5.
