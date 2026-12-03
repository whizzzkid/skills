---
class: principle
source: learnings/skills/git/2026-12-03_bare-repo-stash-check.learned.md
date: 2026-12-03
skill: wk-worktree-cleanup
---

**Rule** — Read every content-scan command's exit status before its output: non-zero is `unknown`, never clean, and
an `unknown` worktree is kept and surfaced like an unmerged one. `git stash` needs a work tree (exit 128 on a bare git
dir); probe `git rev-parse -q --verify refs/stash` there instead (rc 0 = stash, 1 = none, other = error). Check the
in-progress markers too (`rebase-merge`, `rebase-apply`, `MERGE_HEAD`, `CHERRY_PICK_HEAD`, `REVERT_HEAD`,
`BISECT_LOG`), resolved with `rev-parse --path-format=absolute --git-path`.

**Why** — A "nothing in progress" check on a bare git dir ran `git stash list`, got
`fatal: this operation must be run in a work tree`, and reported "no stash"; `rev-parse --verify refs/stash` later found
four stashes. Verified on a scratch repo:

- `git --git-dir=<bare> stash list` → rc 128 with a stash present; `rev-parse -q --verify refs/stash` → rc 0 (stash)
  and rc 1 on a stash-free bare repo.
- `git status --short` prints nothing during a bisect and during an interactive rebase stopped at `edit` on a clean
  tree; the `BISECT_LOG` / `rebase-merge` markers are present.
- Without `--path-format=absolute`, `--git-path` returns `.git/<marker>` relative to the `-C` dir, so an existence test
  run from elsewhere false-cleans. With it, a linked worktree resolves to its own `worktrees/<name>/` marker dir.
- The recipe ran identically under zsh and bash: `in progress:` on a live bisect, `unknown:` on a missing path, silent
  on a clean tree.

**Where** — `SKILL.md` → Step 4, content-scan sub-bullets. The general rule (non-zero state check = `unknown`, ad hoc
included) is folded into wk-workstyle-shell.

**Not changed** — The report's broader "nothing in progress" list also names unpushed commits on every branch. Step 3's
merge check already gates removal on committed work, so it adds no separate probe here.
