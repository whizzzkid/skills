# Terminal worktree cleanup

- Run only inside a linked worktree checkout; skip from repository root.
- Never ask before removal: a clean status, local `HEAD` equal to or an ancestor of the merged PR's `headRefOid`,
  and no open PR targeting `{head}` together authorize it — including when the worktree is the session's current
  directory. Ask only when one of them fails, naming which.
- Capture the current worktree's path before chdir to main (Git refuses to remove the current worktree), then remove
  by that path — never `git wtr "{head}"`, which rebuilds `worktrees/{head}` and misses a directory whose name drifted
  from the branch name:

  ```bash
  wt=$(git rev-parse --show-toplevel)
  main=$(git worktree list --porcelain | awk 'NR==1{print $2}')
  cd "$main" && git worktree remove "$wt" && git branch -D "{head}"
  ```

- Ancestor check: `git fetch origin "pull/{number}/head"` first, because the merge deleted the branch and
  `refs/pull/` keeps the head. Then `git merge-base --is-ancestor HEAD "{headRefOid}"`: rc 0 holds, and that includes
  equality. rc 1 means `HEAD` has commits the merged head lacks, so ask. rc ≥ 2 is an error, never a pass. A remote
  that gained commits the worktree never pulled (a base merge pushed from elsewhere) leaves `HEAD` an ancestor with
  nothing to lose.
- Send that chain as one Bash call, never split into parallel calls; after it, start every call with `cd "$main"`.
  The removed worktree was the session CWD, so any call launched in parallel or later without the `cd` fails to start.
- `git branch -D` force-deletes the local branch; the PR is already confirmed merged, so a branch-merged safety check
  is redundant.
- **PRs the merge closed.** For each `Closes`/`Fixes`/`Resolves #N` in `{body}`, read the PR and its closing event:

  ```bash
  gh api graphql -F n="$N" -f o="{owner}" -f r="{repo}" -f query='query($o:String!,$r:String!,$n:Int!){
    repository(owner:$o,name:$r){pullRequest(number:$n){state headRefName headRefOid author{login}
      timelineItems(itemTypes:[CLOSED_EVENT],last:1){nodes{... on ClosedEvent{closer{... on PullRequest{number}}}}}}}}'
  ```

  - Not a PR, or its `closer.number` is not `{number}` → skip it; this merge did not close it.
  - Find its worktree by branch, not by directory name:
    `git worktree list --porcelain | awk -v b="refs/heads/$ref" '/^worktree /{p=substr($0,10)} $0=="branch " b{print p}'`.
  - Check the same preconditions against its `headRefOid` and `headRefName`. Then append
    `&& git worktree remove "$swt" && git branch -D "$ref"` to the single chain above. Skip the worktree removal when
    it has no worktree.
  - Remote branch: `git push origin --delete "$ref"` only when `author.login` equals `gh api user --jq .login`.
    Otherwise name the branch and ask (a takeover's original branch can belong to someone else).
- Dirty failure → inspect `git status --short`; delete only recognizable test-runner state, `tmp/`, or coverage
  artifacts and retry once. Genuine uncommitted work requires confirmation; never default to `--force`.
