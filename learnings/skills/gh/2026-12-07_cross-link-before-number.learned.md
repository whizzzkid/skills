---
skill: wk-gh
date: 2026-12-07
type: correction
severity: low
verified-against-source: n/a
---

Wrote a supersede comment naming a guessed PR number before the replacement PR's number was known.

**What happened:** The agent opened a replacement PR and closed the old one in the same parallel batch. The closing
comment said "Superseded by #7", but the new PR was #8; an earlier closed number had been skipped.

**Root cause:** The cross-link was composed before `gh pr create` returned, so the number was extrapolated from the
last PR number seen.

**Suggested fix:** Never send a cross-linking write in the same parallel batch as the create that yields the number.
Create, read the number from stdout, then compose the comment.
