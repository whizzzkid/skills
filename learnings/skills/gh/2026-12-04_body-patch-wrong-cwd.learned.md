---
skill: wk-gh
date: 2026-12-04
type: correction
severity: high
verified-against-source: yes
---

A read-modify-write of a PR body run outside the repo blanked the body on GitHub.

**What happened:** `gh pr view --json body > file` ran from a non-repo cwd and failed with "not a git repository".
That left the file empty, and the chained `gh api -X PATCH ... -F body=@file` then overwrote the PR body with "".
The body was recovered from GraphQL `userContentEdits`.

**Root cause:** The chain didn't check that the read succeeded or that the file was non-empty before the write.

**Suggested fix:** For any body sync, run from the repo (or pass `-R owner/repo`). Gate the write with `set -e` and
`test -s file`. Before patching, assert that the replaced substrings exist. Recovery path: GraphQL
`pullRequest.userContentEdits.nodes[].diff`, which holds the prior full body.
