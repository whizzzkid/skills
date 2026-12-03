---
class: principle
source: learnings/skills/git/2026-12-03_bare-repo-stash-check.learned.md
date: 2026-12-03
skill: wk-workstyle-shell
---

**Rule** — A state check that exits non-zero is `unknown`, never clean — ad-hoc checks as much as scripted scans.
Branch on the status before reading stdout, and prefer a probe with no unmet precondition.

**Why** — An agent ran `git --git-dir=<bare> stash list` to confirm nothing was in progress. It exited 128
(`this operation must be run in a work tree`) and printed nothing, and the empty stdout was reported as "no stash";
four stashes existed. Reproduced on a scratch bare repo: rc 128 from `stash list`, rc 0 from
`rev-parse -q --verify refs/stash`.

**Escalation — rung 1 → 2 (`**Important:**`).** The catalog's positive-control section already said "never infer 'no
match' from empty stdout alone — branch on the status" (shipped 2026-10-08, before this report), but scoped to a
per-file parser loop inside a script and kept in this reference only. This re-violation happened on a one-off ad-hoc
check, so the fold widens the scope to ad-hoc checks and lifts the rule into the `SKILL.md` Rules list at rung 2.

**Where** — `SKILL.md` → Rules, the bullet before the trap-catalog pointer. The git-specific mechanics (stash probe,
in-progress markers) live in wk-worktree-cleanup Step 4.
