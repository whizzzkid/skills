---
class: principle
---

**Rule**

Verify any CLI flag against the tool's `--help` before embedding it in a doc,
skill, or committed script.

**Why**

An unverified or stale flag name fails on first run with `flag provided but not
defined` (exit 2). A wrong flag baked into a global instruction breaks every
invocation until someone reads the help output.

## Tool-behavior claims

Relocated from `SKILL.md` Autonomy Rules ("verify mechanism before offering options"). A code comment or option that
states an external tool's behavior (what it checks, passes through, or costs) → grep its source or drive it once on a
scratch copy; check plugin defaults before calling a step cheap or isolated.

**Where**

`skills/workflow/SKILL.md` → Code Standards.
