---
class: principle
date: 2026-12-14
severity: medium
---

# Detect stack membership from GitHub before a retarget

- **Rule:** Before any stack gate or child-PR base retarget, import the stack
  with `gh stack checkout <pr-url>`; only then read `gh stack view --json`. A
  `gh pr edit --base` refused with `part of a stack` routes to `gh stack`
  commands, never a retry or a REST fallback.
- **Why:** Local stack state covers locally tracked stacks only, so a stack
  created on GitHub reads "not in a stack". Native stacks lock each member's
  base, so the manual retarget path is refused outright.
- **Escalation:** The 2026-07-30 membership-parity rule already required the
  import, but it was reached only after a local `gh stack view` detected a
  stack — the miss it exists to catch. Step 1 now runs the import first, and
  the rule is labelled `Important` (one rung).
- **Verification:** Installed `gh stack checkout --help` states that a PR URL
  not tracked locally is resolved by querying the GitHub API, fetching the
  branches, and setting up local tracking.
- **Where:** `wk-gh` → Stack topology section; `wk-pr-merge` → Step 1 stack
  detection and Step 6 retarget; `wk-pr-merge` `references/stack-merge.md`.
