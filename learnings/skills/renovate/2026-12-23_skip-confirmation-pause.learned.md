---
skill: wk-renovate
date: 2026-12-23
type: correction
severity: medium
verified-against-source: n/a
---

The user does not want the Step 1 confirmation pause for several open PRs.

**What happened:** The skill stopped to ask which bumps to exclude; the user answered that no confirmation is needed.

**Root cause:** Step 1 mandates a pause when two or more PRs are open, although invoking the skill already states the intent.

**Suggested fix:** Show the table with majors marked, then proceed. Rely on the major audit and the build gates to exclude a breaking bump.
