---
class: principle
source: learnings/skills/pr-takeover/2026-11-30_fix-failing-prepush-gate.learned.md
date: 2026-11-30
skill: wk-pr-takeover
---

**Rule** — A failing hook or CI gate whose cause is in reach (a red test, a lint error) is work to do: read it,
reproduce, fix in its own commit when the cause predates the change, re-run, push. Never green it by skipping,
deleting, or loosening the check. Ask the user only for a blocker out of reach (credentials, a locked agent, a decision
they own). Under a merge-directed takeover, "predates the PR" sets a separate-commit boundary, never a handoff.

**Why** — A pre-push test failed on an environment-looking cleanup race (a subprocess kept writing to a temp dir after
exit). The agent asked the user to push from their own shell; the user had to redirect it to fix and push. Reading the
test exposed the race and a repeated run confirmed the fix. The installed hook rule's "stop and ask the user to run the
command manually" read as permission to hand back any red gate, contradicting its own "satisfy it" clause — and the
user's shell runs the same hook anyway.

**Classification** — `principle`; wrong-instruction fix in `wk-commit` (the general hook rule) plus a scope bullet in
this skill's Step 6.

**Where** — `skills/commit/SKILL.md` → Hook and verify rules (HARD RULE); `skills/pr-takeover/SKILL.md` → Step 6;
both READMEs.
