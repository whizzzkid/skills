---
class: principle
---

# Never commit in the same parallel batch as the edits it stages

**Rule** — Send `git add` / `git commit` in a later tool call than the Edit/Write calls whose changes they stage. Read
every edit result first, then stage and commit; confirm each intended path landed with `git show --stat HEAD` before
pushing.

**Why**

- Parallel tool calls carry no dependency: a failed edit (e.g. the edit tool refusing an unread file) cannot stop a
  commit sent alongside it.
- A pathspec naming an unchanged file stages nothing for it and raises no error, so the commit lands without the edit
  and only a post-hoc read of the edit result reveals it.
- Generalizes the self-review skill's "payload edits and the POST are sequential" rule and the workflow skill's
  "dependent → sequential calls" rule to the commit step, which had no rule of its own (classified `partial`).

**Where** — `skills/commit/SKILL.md` → Pushing → Staging Discipline.
