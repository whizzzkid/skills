---
class: principle
source: learnings/skills/pr-takeover/2026-12-03_closes-line-for-superseded.learned.md
date: 2026-12-03
skill: wk-pr-takeover
---

**Rule** — A takeover that opens a new PR replacing the original puts `Closes #<original>` on its own line under
`## Meta`; a "supersedes #N" mention only links. The keyword closes the original only on merge into the default
branch; other base → close it after merge. A stacked PR builds on the original and gets no closing line.

**Why** — A takeover PR listed "supersedes #N" under Related and the user had to point out the missing closing
annotation. Step 8 covered continuation notes but never the closing keyword.

**Rejected suggestion** — the learning also proposed saying GitHub does not auto-close a PR from the keyword. Field
evidence contradicts it: PRs named by `Closes #N` in a merged PR carry a `ClosedEvent` whose `closer` is the merged
PR. The wk-pr reference that held the same wrong claim was corrected in this fold.

**Classification** — `principle`; missing-instruction fix in Step 8, plus an over-general-instance correction in
`skills/pr/references/superseded-closed-prs.md`.

**Where** — `skills/pr-takeover/SKILL.md` → Step 8; README Key Phases 8.
