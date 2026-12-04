---
skill: wk-pr-takeover
date: 2026-12-04
type: correction
severity: medium
verified-against-source: yes
---

Check the loaded skill references before asserting platform behavior from memory; label anything unchecked as unverified.

**What happened:** When the user asked about a superseding PR's `Closes #N` line, the agent said GitHub closing
keywords only close issues, so the superseded PR would need a manual close. That was wrong. After the merge, the
superseded PR's `ClosedEvent.closer` was the merged PR, seconds after the merge. The skill references
(`skills/pr/references/superseded-closed-prs.md` and the takeover Step 8 reference) already held the corrected rule,
with this exact probe as evidence.

**Root cause:** The agent answered from stale prior knowledge instead of the skill reference that covers the case. It
then cited a non-evidence signal: an empty `closingIssuesReferences`, which does not index PR targets, so empty
proves nothing about whether the keyword closes PRs.

**Suggested fix:** Before stating how a platform behaves, grep the relevant skill references for the topic and quote
them. If nothing covers it and no cheap probe exists, say "unverified" and give the post-event check instead. For
closing keywords, the post-merge probe is
`pullRequest.timelineItems(itemTypes:[CLOSED_EVENT]){... on ClosedEvent{closer{__typename}}}`. A `closer` set to the
merged PR means the keyword closed it; a manual close leaves `closer` null.
