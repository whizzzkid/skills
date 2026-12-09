---
class: principle
---

# Echo the posted root comment in the terminal

**Rule** — After every pending-review create, recreate, or approve, print the exact root comment that was posted
(verdict line plus `wk-gh` footer) in a fenced `markdown` block in the terminal, every run.

**Why** — The user reports that GitHub's newer pending-review UI does not keep a draft of the root comment for the
submit dialog, so the body may need to be pasted back by hand at submit time. Printing only the review URL leaves the
user to reconstruct it.

**Where** — `SKILL.md` → Phase 5, after the posted / approved summary lines.
