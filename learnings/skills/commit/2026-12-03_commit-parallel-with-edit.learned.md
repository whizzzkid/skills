---
skill: wk-commit
date: 2026-12-03
type: correction
severity: medium
verified-against-source: n/a
---

A commit sent in the same parallel tool batch as an edit shipped without that edit.

**What happened:** A file edit and the `git add`/`git commit` that staged it went out in one parallel batch. The edit
failed (the file hadn't been read yet), but the commit ran anyway, and its pathspec silently left the unchanged file
out. Reading the edit's result afterwards caught it, and an amend fixed it before the push.

**Root cause:** Parallel tool calls don't depend on each other, so a failed edit can't stop a commit sent alongside it.

**Suggested fix:** Never send a commit in the same batch as the edits it stages. Apply the edits, check every result,
then stage and commit in a later call.
