---
class: principle
source: learnings/skills/pr-merge/2026-12-11_ticket-scan-footer-false-positive.learned.md
date: 2026-12-11
skill: wk-pr-merge
---

**Rule** — Detect ticket keys only through `ticket-transition.md`'s terminal-footer strip plus boundary-checked scan;
never run a bare `[A-Z][A-Z0-9]+-[0-9]+` grep over a PR title, body, or commit message.

**Why** — Re-violation of the footer/boundary rule (installed in the reference before this report). A bare grep over
a body carrying the canonical footer returns `<letter><year>-<month>`: the encoded `%7B` before the UTC stamp leaves
a capital letter adjacent to the date. Reproduced: bare grep hits; the installed boundary scan rejects it (the
preceding character is alphanumeric). The rule lived only in the reference, so a run that skipped the reference
reached for the bare pattern.

**Escalation** — rung 1 (reference-only prose) → rung 2 (`**Important:**` bullet in `SKILL.md` Step 7). Also
corrected the over-general bare-pattern instruction in `wk-jira` Stage 1 to strip the footer and scan with
boundaries first, pointing at the same reference.

**Rejected suggestion** — "truncate at the final `---` line": PR prose may contain horizontal rules; the installed
strip removes only the exact terminal footer. "Treat a lone year-month match as noise" is subsumed by the boundary
check.

**Where** — `SKILL.md` → *Steps 7–8*, bullet after the Step 7 pointer; `wk-jira` → Stage 1.
