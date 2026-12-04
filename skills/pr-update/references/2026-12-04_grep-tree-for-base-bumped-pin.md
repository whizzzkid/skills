---
class: principle
date: 2026-12-04
severity: medium
---

# A base-side pin bump is checked tree-wide, not conflict-wide

**Rule** — After integrating a base that bumped a pinned value (version, tag, digest), list the pins the base
changed since the old merge base, then grep the whole integrated tree for each old value. Update every copy that
must follow the base; leave intentional history (changelogs) alone.

**Why** — A textual merge only inspects overlapping hunks. A branch-side file that copies the old pin outside those
hunks merges clean, so neither the conflict loop nor a clean merge surfaces it; the stale copy ships. The
conflicted files are the wrong search scope for a coupled reference.

**Where** — `SKILL.md` → Stage 5 (Re-validate), bullet after the dependency install pre-check. Source: 2026-12-04
session-1 retrospect ("What worked"); previously parked under `wk-pr-resolve`'s
`references/2026-12-04_zero-comments-skipped-integration.md` → **Not changed**.
