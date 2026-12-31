# Stack merge

Applies when Step 1's import (`gh stack checkout {url}`, then `gh stack view --json`) shows the PR is a stack
member, or a Step 6 retarget or merge is refused because of stack membership.

1. `gh stack checkout {url}`.
2. Reconcile membership parity per
   [`2026-07-30_remote-stack-membership-parity.md`](2026-07-30_remote-stack-membership-parity.md).
3. Confirm the authorized set. A stack number selects the whole stack; a PR number includes every lower
   layer through that PR. A bare number resolves as a stack first. Stop on ambiguity or excess scope.
4. Apply Steps 2–5.5 to all members. Save each layer's tested parent and tip before merging.
5. Follow Step 6's ruleset, permission and live-state checks for the stack command in the verified repository.
   Changed heads or membership → restart Step 1. Merge the approved set atomically:

```bash
gh stack merge {stack-or-pr-number} --yes --merge-method {allowed-method}
```

Extension lacks `merge` → stop, request upgrade approval.

Verify every selected PR reached `MERGED` before continuing; queued is not merged.
For remaining layers, [check live ancestry and patch parity](../../gh/README.md) before replay.
