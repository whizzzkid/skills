---
skill: wk-commit
date: 2026-12-04
type: correction
severity: medium
verified-against-source: n/a
---

A temporary WIP commit made to park work is still a commit: sign it like any other.

**What happened:** To switch branches mid-task without stashing, the agent made a "wip" commit with `--no-gpg-sign`,
on the reasoning that it was local and throwaway. The permission classifier blocked it. A normal signed commit worked
first time.

**Root cause:** The signing rule was read as covering only published commits, and a parking commit seemed exempt.
The rule has no such exemption.

**Suggested fix:** Under Commit Signing, state that WIP and parking commits (the environment's stash-alternative)
follow the same rule. Never pass `--no-gpg-sign`; a parking commit that later gets soft-reset still has to be signed
when it is made.
