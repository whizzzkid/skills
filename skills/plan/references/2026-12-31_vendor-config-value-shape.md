---
class: principle
---

**Rule** — Verify a third-party field's accepted shape before writing a plan around it.

**Why** — A reader stub can return valid JSON that the provider refuses to store. Check the field's top-level
type as well as its contents. Do not assume an object wrapper is valid across providers.

**Where** — Step 2.5 scope checks and Step 4 validation.
