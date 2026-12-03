---
skill: wk-commit
date: 2026-12-02
type: correction
severity: medium
verified-against-source: yes
---

A `git push … | tail -1 && next-step` chain ran the next step after a failed push.

**What happened:** A push to the default branch failed (SSH agent refused to sign), but the chain piped push output
through `tail -1`, so `&&` saw tail's exit status 0 and went on to switch the checkout and pull. The local checkout
ended up on the default branch behind the work, and the failure surfaced only from the stderr text.

**Root cause:** A pipeline's exit status is its last command's. The skill already forbids piping a validation gate
before `&&`, but the same trap applies to push, switch, and every other state-changing step in a chain.

**Suggested fix:** Extend the rule from "validation gate" to "any command whose failure must stop the chain":
never pipe it before `&&`. Run push as its own call and branch on its real exit code.
