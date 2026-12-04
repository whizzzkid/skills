---
class: principle
---

# Gate a body read-modify-write on the read

**Rule** — Run any PR/issue body read-modify-write from the repo or with `-R owner/repo`. PATCH only when the read
exited 0, the captured file is non-empty, and every substring being replaced is present; any failed gate stops the
chain before the write. Re-fetch after the write. A blanked body is recoverable from GraphQL
`pullRequest.userContentEdits.nodes[].diff` (newest-first; node 1 holds the prior full body).

**Why** — `gh pr view --json body > file` run outside a repo fails `not a git repository` (rc 1, reproduced) but the
redirect still truncates the file to 0 bytes. A chained `gh api -X PATCH ... -F body=@file` then overwrites the body
with `""` and reports success. The write must be conditioned on the read, not on the write's own exit status. The
existing re-fetch rule only detects the loss after it lands.

**Where** — `wk-gh` `SKILL.md` → Step 3 (read-modify-write rule); gated sequence and recovery query in
`references/github-api-surfaces.md`. Corrected the over-general "no recovery path" claim and ungated read sample in
`wk-pr` `references/pr-description-metadata.md`.

## Verification

- Ungated read from a non-repo cwd: rc 1, 0-byte capture (reproduced).
- `userContentEdits` on a live PR: node 0 `diff` length equals the current body length; node 1 holds the earlier
  revision (verified read-only).
