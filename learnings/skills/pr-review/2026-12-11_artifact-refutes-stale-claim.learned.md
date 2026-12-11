---
skill: wk-pr-review
date: 2026-12-11
type: pattern
severity: medium
verified-against-source: yes
---

A "the job ran stale X" claim was refuted by hashing the file inside the job's real build artifact against both commits.

**What happened:** A CI cache-key fix claimed that a reused image made reviews run older check files. Code tracing
showed the runtime read those files from the mounted checkout, not from the image's embedded copy. The proof was
downloading the job's context artifact from a build where the image was reused, then comparing the file's hash with
`git show <commit>:<path>` and `git show <commit>^:<path>`.

**Root cause:** The image held a copy of the files, but a runtime flag (`--skills-dir`) and the volume mount over it
shadowed that copy. The PR author assumed "embedded in the image" meant "used at runtime".

**Suggested fix:** In Phase 1, for a claim that a cache or image reuse caused stale content, find which consumer reads
the cached copy (grep for the embed symbol's readers). Then confirm it against a real run's artifact or log before
marking the claim Confirmed.
