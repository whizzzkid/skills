---
skill: wk-pr-review
date: 2026-12-09
type: pattern
severity: medium
verified-against-source: no
---

When new code calls a GitHub endpoint, check that the CI token's declared permissions cover it.

**What happened:** A PR added a team-membership lookup on a gating path. Its specs fake the API call as succeeding.
The pipeline mints the app token with only repo-level permissions (contents, pull requests, checks). Listing team
members normally needs org Members read, so in production the lookup may 403 every time. Fail-closed handling would
then hide this as a silent "deny", and the feature would never apply.

**Root cause:** (unverified — inferred from symptom) Faked HTTP specs cannot see token-scope gaps. Reviews trace the
code but not the credential the code runs with.

**Suggested fix:** In Phase 3, when a diff adds a new API endpoint call, grep the pipeline for the token's
`permissions:` string. Post a `question:` if the endpoint needs a scope the string does not list. Separately, a Go
package that embeds a generated, gitignored dir fails `go test` with "pattern ... no matching files" until that dir is
staged. This is a wrong-runner failure, so read the Dockerfile or CI step that stages it before calling the run red.
