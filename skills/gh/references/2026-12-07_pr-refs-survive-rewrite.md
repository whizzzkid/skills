---
class: principle
---

**Rule** — Never present an in-place force-push as a history purge on GitHub. Before promising old commits are gone,
probe `git ls-remote origin 'refs/pull/*'` and the fork count. Any PR ref or fork means old commits stay reachable;
offer only a fresh single-commit repo (rename the old one to free the URL) or a GitHub Support purge request. Rotate a
leaked secret first either way.

**Why** — An agent told a user that squashing the default branch into one orphan commit and force-pushing it would
clean the history before the repo went public. The repo had merged PRs. GitHub's sensitive-data removal docs say a push
"will fail to push any refs starting with `refs/pull/`, since GitHub marks those as read-only". They also say that after
a rewrite and force-push, commits stay accessible "in any clones or forks", "directly via their commit hashes in cached
views", and "through any pull requests that reference them". The doc's remedy is rotation first, then GitHub Support.
`git ls-remote` against a repo with one PR returned its `refs/pull/<n>/head`, which shows the probe works.

**Where** — `SKILL.md` → CI Status and Merge Readiness → "a force-push is never a history purge" HARD RULE.
