---
skill: wk-pr-update
date: 2026-12-11
type: pattern
severity: medium
verified-against-source: n/a
---

A stack where only the lower PRs were rebased (linear) while upper PRs kept merge history can be repaired with merges alone.

**What happened:** The bottom two PRs of a four-PR stack were force-pushed to rebased copies of the same commits; the
upper two then showed CONFLICTING (add/add on files the lower PRs introduced, because the rebased copies share no
merge base with the old ones).

**Root cause:** Rebasing rewrites SHAs, so an upper branch that merged the old lower commits sees the rebased copies as
unrelated additions of the same files.

**Suggested fix:** Before resolving, prove the rebased lower branch is content-identical to its old head apart from the
new base (`git diff <old-head> <new-head>` shows only base-branch files). Then resolve add/add conflicts with the upper
branch's side, and verify each merge with `diff <(git diff <old-upper> HEAD) <(git diff <old-lower> <new-lower>)` —
equal means the merge introduced only the base delta. Push as fast-forwards; no force-push needed. Check the PR
timeline for `HeadRefForcePushedEvent` first to learn who rewrote the lower branches.
