---
skill: wk-workflow
date: 2026-12-23
type: correction
severity: high
verified-against-source: n/a
---

Existing subtractive-first rules did not fire, because nothing required checking them at a set point.

**What happened:** The workflow already says to try simplification first and to weigh additions against the user's
goal. A request for one short comment still became about 1,500 lines, and the user had to raise it. "Only post when we
are sure" had been read as "evaluate every gate in advance", when it could have meant "claim less".

**Root cause:** The rules are advice for each edit, with no measurement. Every step looked justified on its own, and
passing tests and resolved threads looked like progress. The user's correction was also not captured when it was made.

**Suggested fix:**
- Record the original request and an expected line count in the plan. Compare them with the actual diff before every
  push, and stop to ask the user at about three times the estimate.
- When a requirement asks for certainty, consider making a weaker claim before building code to prove a stronger one.
- Report net lines, split into code, tests and docs, in every status update on a PR.
- Treat a question such as "why is this so big?" as a correction that needs a learning in the same response.
