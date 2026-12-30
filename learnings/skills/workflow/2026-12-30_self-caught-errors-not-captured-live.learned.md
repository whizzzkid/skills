---
skill: wk-workflow
date: 2026-12-30
type: gap
severity: low
verified-against-source: n/a
---

Self-caught lint failures and an environment workaround were not captured in the response that caught them.

**What happened:** A linter rejected new test code twice, and a commit needed the login shell to sign; capture was
deferred to the retro.

**Root cause:** The live-capture rule competes with a long autonomous chain and nothing checks it between steps.

**Suggested fix:** Add a capture check to the pre-commit step: any failed gate since the last commit needs a learning.
