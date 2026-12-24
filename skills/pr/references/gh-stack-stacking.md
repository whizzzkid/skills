---
class: principle
---

**Rule** — For a stack of dependent PRs, prefer the `gh stack` extension
(`github/gh-stack`, official, Go, gh v2.0+) over hand-chaining `--base`. The
extension owns branch creation, base chaining, cascading rebase, and linked-PR
submission. Fall back to the manual convention only when it is unavailable.

**Where** — wk-pr "Stacking multiple PRs" subsection.

## Availability probe (run once)

`gh stack` is in private preview and only works when the repo is enabled for it.
Probe before delegating; any non-zero exit → manual fallback:

```bash
gh extension list | grep -q 'github/gh-stack' \
  && gh stack view >/dev/null 2>&1 \
  && echo "gh-stack ready" || echo "manual fallback"
```

- Install if missing (do not assume): `gh extension install github/gh-stack`.
- Metadata lives in `.git/gh-stack` (local, uncommitted). Exit codes: 0 ok,
  3 rebase conflict, 4 GitHub API failure, 8 stack locked by another process.

## Delegated lifecycle (gh-stack available)

- `gh stack init -b <trunk> [branches...]` — start/adopt a stack rooted at trunk.
- `gh stack add -m "<msg>" [branch]` — add a branch on top (run on topmost).
- `gh stack submit` — push every branch AND open one PR per branch, linked as a
  Stack on GitHub with each base set to the branch below (`--auto` to skip the
  editor). This replaces per-PR `gh pr create --base`.
- `gh stack sync --prune` — fetch, cascade-rebase, push, re-link PRs, prune. Use
  after a base moves or a mid-stack PR merges.
- `gh stack rebase` — cascading rebase from trunk up (switches to `--onto` for
  merged PRs); `--continue` / `--abort` on conflict.
- `gh stack view` — inspect branches, ordering, PR links.
- Let the extension set PR bases and stack linkage — do not also hand-edit
  `--base` or inject a manual `## Stack` section.
- The extension does NOT set the title's stack label — still append the
  `[<feature>-part-N/M]` suffix (see below) to every PR title in the stack.

## After a lower layer merges

- Merging lower layers can rewrite each remaining layer's remote branch as a
  linear rebase onto the default branch and retarget its PR there. Local
  merge commits on that layer vanish; the next regular push is rejected
  non-fast-forward.
- Unpushed local commits on the pre-rewrite tip → replay only those commits
  onto the live tip per `wk-pr-update`'s push reference (never merge the stale
  history back in, never force-push over the rewrite).
- Propagate later parent changes with `gh stack sync`, not a merge.

## Existing-stack conflict recovery

1. Import the remote stack and require a clean worktree:

   ```bash
   gh stack checkout <top-pr-url>
   git status --short
   ```

2. Snapshot stack metadata plus every local branch head before rewriting:

   ```bash
   gh stack view --json
   git for-each-ref --format='%(refname:short) %(objectname)' refs/heads
   ```

3. Apply the [stack replay checks](../../gh/SKILL.md#stack-topology-vs-live-pull-request-state).
   Run `gh stack rebase`. Resolve one layer at a time, stage only its resolved
   paths, then run `gh stack rebase --continue`; repeat until complete.
4. Unsafe or ambiguous resolution → run `gh stack rebase --abort`; confirm every
   branch matches the snapshot before choosing another strategy.
5. Verify each lower branch is an ancestor of the next and run the repository's
   full test/pre-push gate for the rewritten stack.
6. Run `gh stack push`. It uses per-branch force-with-lease and is non-atomic:
   a rejected layer can follow successful ones. Re-run after fixing a rejection;
   never report the stack published until every remote head matches its local head.
7. For every PR, verify `headRefOid`, a terminal green CI run for that head,
   review-thread state, and each commit identifier cited in the body.

## Manual fallback (extension absent or repo not in preview)

- Append the stack label `[<feature>-part-N/M]` as the FINAL title token —
  after any Jira `[<KEY>]` suffix. `<feature>` is the stack's shared feature
  slug, `N` the PR's 1-based position in the merge order, `M` the total PR
  count in the stack (e.g. `feat(auth): ✨ add OAuth2 login [<KEY>] [oauth-part-1/3]`).
- Base each PR on the previous one: `--base previous-branch`.
- Each PR must pass CI in isolation — no forward dependencies.
- Inject a `## Stack` section listing all parts with PR numbers and status:

```bash
gh pr create --draft --base previous-branch \
  --title "feat(scope): ✨ description [<feature>-part-N/M]" \
  --body "$(cat <<'EOF'
## Summary
- What changed and why

## Stack
- Part 1: #PR_NUMBER (merged/open)
- **Part 2: this PR**
- Part 3: pending

## Test plan
- [ ] How to verify the changes

EOF
)"
```

- Repo template found → use the template as the body structure and inject the
  same `## Stack` section into it.
