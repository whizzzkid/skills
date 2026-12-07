---
skill: wk-gh
date: 2026-12-07
type: correction
severity: high
verified-against-source: no
---

Claimed a force-push rewrite of the default branch would leave a GitHub repo with clean history; PR refs keep old
commits reachable.

**What happened:** The agent told the user that squashing the default branch into one orphan commit and force-pushing
it, in the same repo, would remove old history before making the repo public. The repo had merged pull requests.

**Root cause:** (unverified — inferred from GitHub's documented behavior) GitHub keeps a read-only `refs/pull/<n>/head`
for every pull request. A force-push cannot delete these refs, so old commits stay fetchable by SHA and visible from the
PR page. The agent did not check whether the repo had any pull requests before making the claim.

**Suggested fix:** Before promising a history purge on GitHub, list the repo's PRs (`gh pr list --state all`). If any
exist, the clean options are a new repo with one commit (rename the old one to keep the URL free) or a purge request to
GitHub Support. Never present an in-place force-push as a purge.
