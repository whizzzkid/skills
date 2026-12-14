# Stack merge

Applies when Step 1's import (`gh stack checkout {url}`, then `gh stack view --json`) shows the PR is a stack
member, or a Step 6 retarget is refused with `part of a stack`.

1. `gh stack checkout {url}`.
2. Reconcile membership parity per
   [`2026-07-30_remote-stack-membership-parity.md`](2026-07-30_remote-stack-membership-parity.md).
3. Apply Steps 2–5.5 to all members.
4. Merge atomically:

```bash
gh stack merge {stack-or-pr-number} --yes --merge-method {allowed-method}
```

Extension lacks `merge` → stop, request upgrade approval.
