---
class: principle
source: learnings/skills/pr-takeover/2026-12-04_unverified-platform-claims.learned.md
date: 2026-12-04
skill: wk-pr-takeover
---

# Answer platform-behavior questions from the references, not memory

- **Rule** — Before telling the user how GitHub behaves (what a keyword, event, or API does), grep the active skills'
  `references/` for the topic and quote the matching rule. If nothing covers it and no cheap probe exists, label the
  claim "unverified" and give the post-event check. Cite only a field that covers the case.
- **Why** — Asked about a superseding PR's `Closes #N` line, the agent said closing keywords close only issues and
  that the superseded PR would need a manual close. Step 8 and the `wk-pr` superseded-PR reference already said the
  opposite, with probe evidence. The agent also offered an empty `closingIssuesReferences` as support. That field
  indexes issues only, so it is empty for a PR target either way. After the merge, the superseded PR's `ClosedEvent`
  named the merged PR as its `closer`.
- **Verified** — A re-probe on a merged combined PR whose `Closes #N` lines named other PRs returned an empty
  `closingIssuesReferences` on the merged PR. The named PR showed `state: CLOSED` and a `ClosedEvent` whose `closer`
  was that merged PullRequest.
- **Where** — `wk-gh` `SKILL.md` gets the general rule, placed after the "can't block merge" HARD RULE. This skill's
  Step 8 closing-keyword sentence is escalated. The `wk-pr` superseded-closed-PRs reference adds the
  `closingIssuesReferences` non-evidence note.
- **Escalation** — Re-violation: the Step 8 sentence "the keyword closes PRs too" had shipped (2026-12-03) before
  this report. It moves up one rung, from baseline to `**Important:**`. The next re-violation moves it to
  `**Very important:**`.
- **Classification** — `principle`, severity medium. The general rule lives in `wk-gh`, which every GitHub
  interaction loads.
