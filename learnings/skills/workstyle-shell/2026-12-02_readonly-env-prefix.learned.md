---
skill: wk-workstyle-shell
date: 2026-12-02
type: correction
severity: medium
verified-against-source: yes
---

A `readonly` constant reused as an env-prefix assignment aborts bash at runtime; `bash -n` and shellcheck miss it.

**What happened:** A script declared `readonly MISE_VERSION=...` (following the "named constants" rule) and later ran
`curl … | MISE_VERSION="$MISE_VERSION" sh`. Bash rejected it with "MISE_VERSION: readonly variable". Neither `bash -n`
nor shellcheck flagged it; only an end-to-end run on a bare container did. Separately, the repo lint script globbed
specific directories, so a new root-level script was never linted (the reported file count did not change).

**Root cause:** An env prefix (`VAR=x cmd`) is an assignment, and assigning to a readonly variable is a runtime error.

**Suggested fix:** Add to the rules: never give a readonly constant the same name as an env var you pass to a child
process (use `readonly MISE_PIN=…` then `MISE_VERSION="$MISE_PIN" cmd`). When adding a script, check that the lint
gate's file count goes up, and run new install scripts end to end at least once.
