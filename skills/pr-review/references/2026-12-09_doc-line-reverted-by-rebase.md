---
class: principle
---

# Restored doc sentence from a stale branch

**Rule** — When a hunk edits an existing doc sentence about a guard, permission, or other control, run
`git log -S '<phrase>' -- <file>` on both the old and the new wording, in every mode. A phrase that base removed on
purpose and the branch re-adds is a stale-branch regression: check the control it describes against its source of
truth before treating the sentence as an ordinary edit.

**Why** — A long-lived branch whose rebase or merge kept its own copy of a sentence shows the re-add as a plain
wording change. The diff alone cannot show the add, remove, re-add history, and the restored sentence can claim a
security control that does not exist. A review focused elsewhere (the user's focus argument) still has to catch it.

**Where** — `SKILL.md` → Phase 3, beside the reworded-message check.
