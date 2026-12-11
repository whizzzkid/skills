---
class: principle
---

# Trace a stale-content claim to the copy actually read

**Rule** — a PR claim that a reused image, cache, or vendored copy made a run use stale content is checked in two
steps: grep which consumer reads the cached copy, then hash the file inside a real run's artifact (or log) against
both commits (`git show <commit>:<path>`, `git show <commit>^:<path>`). Until both hold, the claim stays Unverified.

**Why** — a copy embedded in an image or cache is not proof the runtime reads it. A volume mount or a path flag can
shadow it, so "the image held the old file" and "the run used the old file" are different facts. The real-run hash
settles which one the job saw.

**Where** — `SKILL.md` → Phase 1 → Claims → stale-content sub-bullet; README behavior bullet of the same name.
