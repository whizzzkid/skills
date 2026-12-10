---
class: principle
source: learnings/skills/pr-resolve/2026-12-10_bot-thread-ids-rotate.learned.md
date: 2026-12-10
severity: medium
---

# Bot thread IDs rotate on every push

**Rule** — re-fetch unresolved threads immediately before each reply/resolve batch and target bot threads by
`(path, finding title)`, never by a thread ID read before the latest push. One bot triage round per push.

**Why** — review bots retract and repost their threads against each new head. Replies to IDs fetched before the
push failed with "Could not resolve to a node". The line number can shift between reposts, so the finding title
is the steadier key.

**Re-violation escalation** — the ID-refresh rule already lived in `commands.md` §8 (installed 2026-07-22) as
baseline prose. Escalated one rung: `**Important:**` bullet in `SKILL.md` Step 8, and the §8 match tuple now
leads with `(path, finding title)`.

**Already covered (not re-folded)** — "refute findings by reading the code before fixing them" is Step 4's
"Reproduce external findings before acting".

**Where** — `SKILL.md` Steps 7–8; `references/commands.md` §8.
