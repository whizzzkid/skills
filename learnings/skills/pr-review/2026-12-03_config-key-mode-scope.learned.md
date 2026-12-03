---
skill: wk-pr-review
date: 2026-12-03
type: pattern
severity: medium
verified-against-source: yes
---

A prompt/config-only PR that adds a declarative key can make claims the key's consumer doesn't keep.

**What happened:** A PR added a frontmatter key that withholds low-severity findings and claimed they are "not posted".
Grepping the key's consumer found that the filter only runs in one of the two run modes the file declares. The other
mode ignores the key, and an existing unit test pins that behavior. The finding was posted as a `question:` because the
production mode is set in the agent environment, not in the repo.

**Root cause:** The diff touched only data files, so a diff-only light review would have confirmed the claim from the
key's name alone.

**Suggested fix:** In Phase 1 claims, when a PR adds or changes a config or frontmatter key, grep that key's consumer
and check which modes or paths actually apply it. Find an existing test that pins the behavior and run it as the
one-run proof. A Go package that embeds a directory needs that directory filled in (copied, then removed) before
`go test` can compile.
