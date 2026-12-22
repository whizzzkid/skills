# wk-commit

> Use for all git commit and push operations. Enforces conventional commits with a single emoji, mandatory `-S` commit
> signing and `gpgsig` verification, `Assisted-by:` trailers, strict hook and staging safety, safe push handling, and
> post-push PR sync.

**Version:** `2026.12.22-093651`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | "commit this", "push", `/wk-commit` |
| Model-invocable | automatic on any git commit or push operation |

## How It Works

```mermaid
flowchart TD
    A[Edit files & verify results] --> B[Stage explicit paths]
    B --> C[Build HEREDOC message<br/>type + scope + 1 emoji + Assisted-by]
    C --> D[git commit -S — hooks enabled]
    D -->|Hook fails| E[Reproduce & fix cause, re-stage, retry]
    D -->|Success| F[Verify gpgsig & git show --stat HEAD]
    F --> G{Mise repo?}
    G -->|Yes| H[mise exec -- git push]
    G -->|No| I[git push]
    H & I -->|Non-fast-forward| J{Old upstream ancestor?}
    J -->|Yes| K[git pull --no-rebase & push]
    J -->|No: rewritten| L[Replay unpushed commits only]
    H & I -->|Success| M{Open PR?}
    M -->|No| N[Done or open via wk-pr]
    M -->|Yes| O[PR Sync via wk-gh]
```

## Key Rules

- **Single emoji, classifier wins:** `<type>(scope): <emoji> subject` via HEREDOC; classifiers beat action emojis
  (`📌` over `🔧`, `🛡️` over `✨`), with `🤖` as the fallback.
- **Mandatory commit signing (`-S`) & verification:** always pass `-S` on `git commit` (zero WIP/local-only
  exemptions, never `--no-gpg-sign` or `commit.gpgsign=false`), verify the raw `gpgsig` header on `HEAD` before
  pushing, re-sign on rewrites, and probe the login shell on signing failure without ever editing `git config --global`.
- **Closed trailer set:** always append `Assisted-by: <Agent> <version>` on agent-created commits; never copy trailers
  from neighbouring commits or fabricate `Co-Authored-By:` emails.
- **Hooks are never bypassed:** `--no-verify`, `LEFTHOOK=0`, `HUSKY=0`, `SKIP=`, and `core.hooksPath` overrides are
  forbidden. Never pipe commit/push output before `&&` where a downstream command masks exit status.
- **Staging safety:** stage explicit file paths when untracked files exist, re-stage edited files before committing,
  never batch edits with `git add`/`git commit` in parallel, and read committed content via `git show` instead of
  mutating the tree with `stash`/`checkout`/`reset`.
- **Safe pushing & PR sync:** push immediately after commit (under `mise exec --` in mise repos), use
  `--force-with-lease` only on authorized rewrites, and sync any open PR title/body via [`wk-gh`](../gh/README.md) (or
  open one via [`wk-pr`](../pr/README.md) when authorized under [`wk-workflow`](../workflow/README.md)).
