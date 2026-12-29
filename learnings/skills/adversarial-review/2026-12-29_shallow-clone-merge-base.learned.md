---
skill: wk-adversarial-review
date: 2026-12-29
type: gap
severity: medium
verified-against-source: yes
---

The context step assumes full history; in a shallow clone `git merge-base` exits 1 and the three-dot diffs are unusable.

**What happened:** The merge-base command failed with no output, and `HEAD^` did not resolve either. The review fell
back to the hosting API: PR diff for the change, and base-ref file contents for pre-change copies.

**Root cause:** No shallow-repository branch in Step 1; `git rev-parse --is-shallow-repository` printed `true`.

**Suggested fix:** Check for a shallow clone before computing the merge base. When shallow, take the diff from the PR
API and fetch pre-change files at the base ref, and tell subagents not to use local base diffs.
