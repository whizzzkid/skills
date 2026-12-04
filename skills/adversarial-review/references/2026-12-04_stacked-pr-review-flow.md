---
class: principle
---

# Review a PR stack once, fix on the introducing layer

- **Rule** — A stacked PR whose lower layers carry no clear record is reviewed once, from the top layer, over the
  cumulative diff against the default branch. Attribute each finding to the lowest layer whose own diff adds the line,
  fix it there bottom-up, propagate upward per `wk-pr`'s stacking rules (merge for a manual stack, the stack tool's sync
  for a tool-managed one; never hand-rebase a pushed layer), and write a verdict record for every covered layer head.
- **Rule** — `.review-playground/` not ignored (`git check-ignore -q` fails) → append it to
  `$(git rev-parse --git-path info/exclude)`, never to a committed `.gitignore`.
- **Why** — The skill described a single PR only. Step 1 resolves `BASE` from the PR's `baseRefName`, so a stacked
  layer's review saw only its own slice: cross-layer interactions went unseen, a stack cost one dispatch per layer, and
  a record written only for the top head left lower layers' merge gates with nothing to read. An unignored playground
  shows as untracked and reads as uncommitted work on re-invoke. Verified: `--git-path info/exclude` resolves to the
  common git dir from a linked worktree, and one entry there ignores the folder in every worktree.
- **Where** — `SKILL.md` Step 1 (stack bullet), Step 5 (playground sub-bullet), Step 6 (per-layer records), Step 7
  item 1 (fix routing).

## Not adopted

- "Propagate by merging, never by rebasing" as a blanket rule — `wk-pr` already requires the stack tool's sync, not a
  merge, for a tool-managed stack; the fold defers to `wk-pr` (installed rule wins).
