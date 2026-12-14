---
skill: wk-gh
date: 2026-12-14
type: surprise
severity: medium
verified-against-source: yes
---

Retargeting a child PR fails when the PRs form a native GitHub stack.

**What happened:** The merge flow tried `gh pr edit <child> --base <default>` before merging the parent with branch
deletion. GraphQL returned "Cannot change the base branch because the pull request is part of a stack". The local
`gh stack view` reported that the branch was not in a stack, because the stack had been created remotely.

**Root cause:** Native stacks lock each member's base. Local stack state can be missing a stack that exists on the
remote.

**Suggested fix:** Before retargeting, run `gh stack checkout <pr-url>` to import the remote stack. If membership
matches, merge atomically with `gh stack merge <stack-number> --yes --squash` and skip the manual retarget.
