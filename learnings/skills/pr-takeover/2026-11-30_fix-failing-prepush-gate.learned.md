---
skill: wk-pr-takeover
date: 2026-11-30
type: correction
severity: medium
verified-against-source: yes
---

A failing pre-push gate under a "make this mergeable" directive is in-scope work; fix it, never hand the push back.

**What happened:** A pre-push `go test` failed on an environment-looking cause: an integration test's `t.TempDir`
cleanup hit "directory not empty" because a real third-party CLI kept writing to its home dir in the background after
the test's subprocess exited. The agent stopped and asked the user to push from their own shell. The user replied
"fix and push, why do you want me to push?".

**Root cause:** The agent treated "not caused by this PR's diff" as "out of scope". The hook rule says to ask the user
only when the hook can't be satisfied. Here the agent could satisfy it: reading the test showed the cleanup race, and
re-running it with `-count=3` confirmed the fix.

**Suggested fix:** In wk-pr-takeover (and the wk-commit hook rules), when a merge-directed takeover hits a failing
pre-push or CI gate, read the failing test, reproduce it, and fix it in a separate commit before pushing. Ask the user
only when the blocker is out of the agent's reach (credentials, a locked SSH agent, a decision the user owns). "The
failure predates the PR" justifies a separate commit, not a handoff.
