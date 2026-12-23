---
skill: wk-pr
date: 2026-12-23
type: correction
severity: high
verified-against-source: yes
---

The metadata rule protects collapsed context blocks even when they describe a design that no longer exists.

**What happened:** A PR's design was replaced and its description was rewritten, but the original agent prompt stayed in
a collapsed block with a note calling it outdated. A bot reviewer read the prompt as requirements and raised two false
findings against the new code. The user had to point out that the description should already have been corrected.

**Root cause:** Two rules conflict. The post-push sync says the body must reflect current behavior. The metadata rule
says to keep `<details>` context sections verbatim, with no exception for stale ones. The sync's drift table does not
list embedded prompts or specs either.

**Suggested fix:**
- Metadata rule: keep links, trailers and issue keywords verbatim. Remove `<details>` prompts or specs from the
  protected list, and treat them as content that must match the current design.
- Drift table: add "embedded prompt, spec or requirements describe a replaced design". Fix: replace the block with one
  line saying so, since the original stays in the edit history.
- Labeling a block as outdated is not enough, because review bots read the whole body.
- When only the body's requirements changed, update it before the push, because bots review on push. SHA links can
  still be added afterwards.
- On a design change, check every message or claim in the new version against the code again. One false condition was
  carried over from the old design and was only found later.
