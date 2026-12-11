---
class: principle
skill: wk-plan
date: 2026-12-11
severity: medium
---

# Read what a library default protects before flipping it

- **Rule** — When the simplest-viable gate proposes flipping a library or framework default (especially one that keeps
  or discards data) instead of the user's chosen mechanism, grep the library's README and source for the setting and
  list every internal consumer first. State any consumer in the recommendation; unresolved → keep the user's design.
- **Why** — A plan replaced a user-chosen scheduled cleanup with a one-line config that stopped a job queue retaining
  finished records. It checked only external readers of the data. Review showed the retained records backed the
  queue's own recurring-task dedup across concurrent schedulers, and the change was reworked back to the original
  design.
- **Where** — `SKILL.md` Step 2.5: new "Default-flip probe" bullet; Step 4 probe list.
