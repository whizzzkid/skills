# wk-commit

> Use when creating git commits or pushing code. Enforces conventional commits with emoji, commit signing, and safe push behavior.

**Version:** `2026.12.24-235533`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | "commit this", "push", `/wk-commit` |
| Model-invocable | automatic on: any git commit or push operation |

## How It Works

```mermaid
flowchart TD
    A[Stage files] --> B[Build commit message<br/>action + scope + emoji + body]
    B --> C[git commit via HEREDOC<br/>signed, no --no-verify]
    C -->|Signing failure| D[Stop: tell user to fix<br/>GPG/SSH agent]
    C -->|Hook failure| E[Reproduce + fix the cause, re-run;<br/>ask user only if out of reach]
    C -->|Success| F{Mise-managed repo?}
    F -->|Yes| G[mise exec -- git push]
    F -->|No| H[git push]
    G & H -->|Rejected| I[Report rejection<br/>Ask how to proceed]
    G & H -->|Non-fast-forward| Q{Old upstream still<br/>an ancestor?}
    Q -->|Yes| R[git pull --no-rebase<br/>then regular push]
    Q -->|No: remote rewritten| S[Replay unpushed commits<br/>per wk-pr-update]
    G & H -->|SSH agent refused| P["ssh-add -l, pin the local key<br/>via GIT_SSH_COMMAND, else ask user<br/>to unlock or restart agent"]
    G & H -->|Success| J{Open PR exists?}
    J -->|No| K[Done]
    J -->|Yes| L[PR Sync: compare title+body<br/>vs post-push branch state]
    L -->|No drift| M[Report: already in sync]
    L -->|Drift detected| N[gh pr edit with refreshed<br/>title + body]
    N --> O[Report: PR updated]
```

## Noteworthy

- **Scripted commits:** check branch availability, stop on a failed switch, and verify the active branch before staging.

- **Push is part of the commit sequence**, not a separate step — every commit is followed by a push unless the user has explicitly said not to. Silent skip is a violation, and so is ending the turn with push or PR creation listed as "next". The first push of a brand-new branch with no open PR pushes without asking whenever the session is authorized — any implementation directive under [`wk-workflow`](../workflow/README.md)'s mandated PR lifecycle, a repo mandate, or an explicit publish prompt, in or out of auto mode — and confirms only in exploratory or analysis-only sessions, to avoid orphaned remote branches.
- **Exactly one emoji per commit subject** — classifiers beat primary action emojis (`📌` beats `🔧` for a pin), and `🤖` is the canonical fallback for agent-authored or mixed-bag commits rather than stacking multiple emojis.
- **A non-fast-forward push is classified before it is merged** — the old upstream still being an ancestor of the
  fetched remote means it only advanced (merge it in); otherwise the remote was rewritten, e.g. by stack tooling after
  a parent layer merged, and only the unpushed commits are replayed per
  [`wk-pr-update`](../pr-update/README.md) — never a merge that reinstates discarded history, never a force-push.
- **Never pipe a chain-stopping command before `&&`** — a pipeline's status is its last stage's, so `lint | tail -1 && git commit` commits on a failing lint and `git push | tail -1 && git switch` moves the checkout after a refused push; run push as its own call and branch on each command's real `$?`.
- **Dependent commit chains fail fast** — every grouped stage/verify/commit/push shell starts with
  `set -euo pipefail`, so an early failure cannot be hidden by later output or followed by a checkout move.
- **A commit never shares a parallel tool batch with the edits it stages** — parallel calls do not gate on each
  other, so a failed edit still lets the commit land without it; edit, check every result, then stage and commit.
- **PR Sync runs after every successful push** to a branch with an open PR — title and body are diffed against the post-push state and updated if they have drifted. Metadata and human input are kept and everything else must match the branch, per [`wk-pr`](../pr/README.md)'s list. A push that replaces the design corrects the body's stale requirements first.
- **Hooks are never bypassed** — `--no-verify` and every env/config disable (`LEFTHOOK=0`, `HUSKY=0`, `SKIP=`)
  are the same forbidden bypass; satisfy the failing gate instead (fix a red test or lint in reach, never hand
  the push back). With unowned untracked files in the tree, stage explicit paths, never a directory.
- **Signing is non-negotiable** — `--no-gpg-sign`, `-n`, and `git -c commit.gpgsign=false` are forbidden, WIP and
  parking commits included. For signed merges or rewrites, verify the configured key and SSH agent from the exact
  execution shell before starting.
  If only the login shell exposes both, run there with the verified key through one-shot `git -c`; only a completed
  signed commit with a raw `gpgsig` header proves success. On a signing failure, a key missing from config files
  proves nothing: probe the login shell for env-delivered config (`GIT_CONFIG_PARAMETERS` / `GIT_CONFIG_COUNT`,
  presence only) and commit through it — never ask the user to edit git config.
- **An SSH-agent refusal on push gets one diagnosed retry, then a user ask** — `ssh-add -l` first, since a multi-key
  agent can offer another machine's key it cannot sign with; pin this machine's key for the retry through a one-shot
  `GIT_SSH_COMMAND` (`IdentitiesOnly=yes`, public half via `-i`), never by editing SSH or git config. Never chained
  HTTPS fallbacks: a global `insteadOf` rewrite silently sends an HTTPS retry back to SSH, and a userinfo URL that
  dodges it leaves the `gh` credential helper with no password to give.
- **`mise exec --` is required before push** in mise-managed repos — without it, git hooks (lefthook, husky) fail with exit 127 for tools like `lychee` and `shellcheck`. Never `eval "$(mise activate bash)"`; the supported single-command form is `mise exec --`.
- **Post-CI squash offer** fires when ≥3 `fix(ci):` commits exist with a net diff under 50 lines — never auto-squashes, always asks, and requires explicit user approval for the mandatory force-push. A single trivial follow-up correcting the immediately prior commit gets an explicit `--amend` approval prompt at the fix site (auto mode blocks `--amend`), not silent accumulation.
