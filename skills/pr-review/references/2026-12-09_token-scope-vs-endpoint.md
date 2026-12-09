---
class: principle
skill: wk-pr-review
date: 2026-12-09
severity: medium
---

# A new API call is only as good as the credential it runs with

**Rule** — When a diff adds a call to an external API, read the token's declared scope where it is minted (workflow
`permissions:`, app-token step, service-account role) and compare it with the endpoint's documented requirement.
A scope the token lacks → `question:` naming it.

**Why** — A PR added a team-membership lookup on a gating path, with specs that fake the HTTP call as succeeding.
The pipeline minted its app token with repo-level permissions only. GitHub documents the team-members listing as
needing the organization Members (read) permission, so every production call may 403, and fail-closed handling would
hide that as a silent deny. Faked-HTTP specs cannot see a scope gap, and a code trace never reaches the credential.

**Verified against source** — The endpoint's permission requirement matches GitHub's REST permission docs. Not
reproduced against a live token, so the rule asks a `question:` rather than raising a `concern:`.

**Where** — `SKILL.md` → Phase 3, beside the context-field production-input rule. The Go embed note from the same
report extends [`2026-12-03_embed-generate-before-test.md`](2026-12-03_embed-generate-before-test.md)
(already covered by Phase 1's wrong-runner rule; not escalated).
