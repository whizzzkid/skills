---
name: wk-commit
description: >-
  Use for all git commit and push operations. Enforces conventional commits
  with emoji, commit signing, and safe push behavior.
allowed-tools:
  - "Bash(git add:*)"
  - "Bash(git commit:*)"
  - "Bash(git push:*)"
  - "Bash(git stash:*)"
  - "Bash(git status:*)"
  - "Bash(git diff:*)"
  - "Bash(git log:*)"
  - "Bash(gh pr view:*)"
  - "Bash(gh pr edit:*)"
  - "Bash(gh pr list:*)"
  - AskUserQuestion
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
env-vars:
  - WK_SKILLS_EMPLOYEE_EMAIL
metadata:
  author: whizzzkid
  version: "2026.12.24-235533"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Commit

## Commit Message Format

- **Format:** `<action>(optional scope): <emoji> work-done` — conventional commits with emoji after the colon; emoji is
  REQUIRED.
- Pick the emoji matching the action: `skills/commit/references/emoji-cheatsheet.md` (every mapping with a worked
  example).
- **Exactly one emoji per commit subject. No stacking.** Pick the single most specific emoji that names the change.
  Primary action emoji + classifier both fit → **use the classifier** (`📌` beats `🔧` for a version pin; `⬇️` beats 🐛 for
  a downgrade; `🛡️` beats ✨ for a guardrail). Two classifiers both relevant → pick the one a future reader would `grep`
  first.
- **Fallback when no emoji fits: 🤖** — mixed-bag commit, agent-driven mechanical change with no single observable shape,
  "miscellaneous"; use it rather than stacking or a poor fit. 🤖 also fits fully agent-authored commits with no
  human-curated intent.

Always pass commit messages via HEREDOC:

```bash
git commit -m "$(cat <<'EOF'
feat(scope): ✨ description of the change

Optional body with more detail.

Assisted-by: <Tool/Agent Name> <version>
EOF
)"
```

**HARD RULE — every agent-created commit carries an `Assisted-by:` trailer.** This skill is model-invocable → any commit
it produces is agent-created.

- Append `Assisted-by: <Tool/Agent Name> <version>` to the footer (trailer block after the blank line ending the body).
- Fill both fields from the **running agent**: tool/CLI name + model or release version (e.g.,
  `Assisted-by: Claude Code (claude-opus-4-7)`). Never invent a version — if unknown, use the tool name alone
  (`Assisted-by: <Tool/Agent Name>`).
- Add one `Assisted-by:` line per distinct agent that materially authored the commit, alongside any co-author /
  `Generated with` trailer the rules below admit. Omit only for a purely human-authored commit with no agent
  involvement.

**HARD RULE — the trailer set is closed; never copy a neighbour's.**

- `Assisted-by:` is the only trailer this skill adds on its own initiative.
- Add any other trailer **only** where the user, or an invoking skill's explicit directive, calls for it on that commit
  — never inferred from sibling commits, branch history, or the mere availability of an employee-email env var.
- Never derive a trailer block from neighbouring commits: a human stamped one there by decision, and that decision does
  not transfer.
- **Self-attribution is redundant:** even when directed, skip `Co-authored-by:` for the current user when they match the
  PR author.

**HARD RULE — never fabricate a `Co-Authored-By:` email.**

- Never build a human's email from a GitHub login + a guessed domain (`<login>@<company>`).
- Current user's co-author trailer, **once directed per the closed-set rule above** → use `$WK_SKILLS_EMPLOYEE_EMAIL`
  verbatim. **`$WK_SKILLS_EMPLOYEE_EMAIL` unset/empty → STOP:** emit no human co-author trailer; require the var (never
  guess, never silently omit it).
- Another person's co-author → their `<id>+<login>@users.noreply.github.com` form only; omit the email if unknown. Never
  a corporate-domain guess.

## Commit Signing

- **Important — sign every commit; a commit's lifetime grants no exemption.** Never use `--no-gpg-sign`, `-n`, or
  `git -c commit.gpgsign=false`. A WIP or parking commit (the stash alternative before a branch switch), a local-only
  commit, or one a later soft-reset discards is signed when made. (A "throwaway" commit reads as exempt; the rule has
  no such carve-out.)
- **Important — on signing failure, probe the login shell before touching or proposing any config change.** Config
  files lacking the key prove nothing: signing config often arrives as env (`GIT_CONFIG_PARAMETERS`,
  `GIT_CONFIG_COUNT`) exported only by the login profile, which a non-login agent shell never inherits.
  - Test presence only, never print the value:
    `"$SHELL" -lic '[[ -n "${GIT_CONFIG_PARAMETERS:-}${GIT_CONFIG_COUNT:-}" ]]' && echo set`.
  - Set there → run the commit/push through `"$SHELL" -lic '…'` (message via `git commit -F <file>`).
  - Never write `git config --global` to fix signing; asking the user to edit git config is the same violation.
- Re-sign every commit a rewrite touches. "No signature" is usually a local-verification false alarm — check the raw
  `gpgsig` header. Diagnosis, rewrite preservation, false alarms:
  [`references/commit-signing.md`](references/commit-signing.md).

## Pushing

- **Push after every commit unless the user explicitly said not to** — the push is the tail of the commit sequence, not
  a separate step the user must request.
  - **Important — never end a turn between commit and push, or between an authorized first push and `wk-pr`.** A
    summary listing them as "next" is a stall; run them in the same turn. (The commit summary feels like a turn
    boundary; it is not one.)
- **Important — first push of a brand-new branch: an authorized session pushes; only an unauthorized one confirms.**
  The push mandate applies once a branch has an upstream or an open PR. For a push that would create a *new* remote
  branch (no upstream tracking) while `gh pr view 2>/dev/null` finds no open PR:
  - **Authorized → push without asking, then invoke `wk-pr`.** Any implementation directive (*implement*, *fix*,
    *build*, *ship X*) running under `wk-workflow`'s mandated PR lifecycle authorizes it, as does a repo or
    agent-instruction mandate or an explicit publish prompt (*open a PR*, *create a ticket to track this*). Auto mode is
    not a precondition — the mandate authorizes publication, not the permission mode.
  - **Confirm only** in exploratory, analysis-only, or spike sessions where publishing is genuinely optional. The
    no-upstream signal alone never means unclear intent.

  ```bash
  git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null \
    || echo "no upstream — first push: push if authorized, else confirm"
  ```
- Push blocked (branch protection, no upstream branch, rejection) → report it explicitly to the user. Never silently
  skip the push.
- Pre-push hooks run → emit a one-line note before `git push` that hooks may take ~30s, then report the result when it
  returns.
- Always use regular `git push`. Never `--force` or `--force-with-lease` unless the user explicitly asks for a force
  push, or commits were rewritten (rebase/amend) and the branch was already pushed.
- **Mise-managed repos:** `.mise.toml` / `.tool-versions` present → run push and any commit-time hook trigger as
  `mise exec -- git push`; never `eval "$(mise activate bash)"` (hooks exit 127 `command not found` otherwise).
  Rationale: [`references/2026-05-28_mise-exec-not-activate.md`](references/2026-05-28_mise-exec-not-activate.md).

### Hook and verify rules

- **HARD RULE — never bypass hooks, by any mechanism.** `--no-verify` and every env/config disable (`LEFTHOOK=0`,
  `HUSKY=0`, `SKIP=<hook>`, a `core.hooksPath` override) are the same bypass — all forbidden, when committing or pushing.
  One failing gate is a requirement, not an obstacle: satisfy it (e.g. co-stage the file it demands); never disable the
  suite (every other gate's defects then ship unchecked). Hook failing on a cause in reach (a red test or lint) → read
  it, reproduce, fix (own commit when the cause predates the change), re-run; never skip, delete, or loosen the check.
  Ask the user only for a blocker out of reach (credentials, a locked agent, a decision they own) — never hand the push
  back to run in their shell (the same hook runs there).
- **Never truncate `git commit` output so a hook abort is hidden:** `| tail -N` drops both the hook's `✗`/error block
  and the `[branch sha]` success line. Show full output or append `&& echo OK`, and confirm HEAD advanced
  (`git rev-parse HEAD`); treat an absent `[branch sha]` confirmation as a failed commit, not a display artifact.
- **Important — never pipe a command whose failure must stop the chain before `&&`:** a validation gate, `git commit`,
  `git push`, `git switch`, `git pull` — any gate or state-changing step. `<cmd> | tail -1 && next` gates on `tail`'s
  status (always 0), so a failing lint commits and pushes, and a refused push still switches and pulls. Run push as its
  own call and branch on its real exit code; elsewhere redirect output to a file, capture `$?`, and branch on it — or
  `set -o pipefail` first (escalated from the fail-fast chain rule in
  [`references/staging-discipline.md`](references/staging-discipline.md)).
- **Self-heal stale-bundle hook failures:** pre-push hook fails with `GemNotFound` / `Bundler::GemNotFound` /
  `Could not find gem` (stale local bundle after a base bump or rebase) → run `bundle install`, then retry the push
  once. Escalate only if `bundle install` fails or the hook fails again after it.
- **Push auth fails on an SSH-agent refusal** (`sign_and_send_pubkey: signing failed`, `agent refused operation`,
  `communication with agent failed`) → run `ssh-add -l` first (a multi-key agent may offer another machine's key first,
  which it cannot sign with — reads as "locked"):
  - Several keys for the host → write this machine's public half to a temp file (`ssh-add -L | command grep '<label>'`)
    and make the one retry `GIT_SSH_COMMAND="ssh -o IdentitiesOnly=yes -i <tmp.pub>" git push`; the agent signs with the
    matching private key. One-shot env only — never edit `$HOME/.ssh/config` or git config.
  - One key, or the pinned retry still refused → stop and ask the user to unlock or restart their SSH agent.

  Never chain transport workarounds (each fails with a new error, inviting re-diagnosis of a known fault):
  - A global `url.<ssh>.insteadOf https://<host>/` silently rewrites an HTTPS retry back to SSH — check with
    `git ls-remote --get-url <url>`.
  - A userinfo URL (`https://<user>@<host>/…`) dodges the rewrite, but the `gh` credential helper answers nothing for
    a username it does not own.
- Regular push rejected → tell the user and ask how to proceed; never automatically force-push.
- Push rejected non-fast-forward (remote diverged) → capture `OLD=$(git rev-parse @{u})`, fetch, then test
  `git merge-base --is-ancestor "$OLD" @{u}` and `git cherry @{u} HEAD`:
  - rc 0 and no `-` line (remote only advanced) → default to `git pull --no-rebase` (merge), then retry the regular
    push. Rebase only when the user explicitly asks for clean linear history.
  - rc 1, or a `-` line (a local commit sits upstream under a new SHA) → remote rewritten (e.g. stack tooling rebased
    the layer after a parent merged): never merge, never force-push; replay only the unpushed commits per
    `wk-pr-update` Stage 6. (A merge reinstates the history the rewrite discarded.)
- Force-push classifier-blocked after an authorized rewrite → surface the exact `git push --force-with-lease` (never
  `--force`) for one-time approval in the same response; the denial needs approval, not a hard stop. Declined → push the
  rewritten commits under a **new branch name** and repoint the PR. Never `--no-verify` or otherwise bypass the block.

### Staging Discipline

- Before creating a branch for scripted commits, check local refs and worktrees for a name collision.
- Stop explicitly on switch failure (`git switch … || exit 1`); do not rely on `set -e` alone.
- Before staging the series, require `git branch --show-current` to match the intended branch exactly.
  Stop on error, detached HEAD, or mismatch (a failed switch can leave the previous branch active).

Delete handoff docs in the same commit as the work they describe. Exclude ephemeral working docs (`docs/plans/`). Verify
staged set matches intent before grouped commits (`git diff --cached --name-only`). Stage generated artifacts
individually — never blanket `git add` a generation dir. Full rules:
[`references/staging-discipline.md`](references/staging-discipline.md).

- **Tree holds untracked files this commit does not own → stage explicit file paths, never a directory or `-A`**
  (directory staging sweeps pre-existing untracked files into the commit).
- **Re-stage a file edited after it was staged:** hooks inspect the **staged** snapshot, not the working tree. After any
  Edit/Write to a file already in the index, re-run `git add <file>` before committing. Detect the gap (overlap =
  re-stage needed):

  ```bash
  comm -12 <(git diff --name-only | sort) <(git diff --cached --name-only | sort)
  ```
- **Important — never send `git add`/`git commit` in the same parallel tool batch as the Edit/Write it stages.**
  Parallel calls never gate on each other: a failed edit still lets the commit run, and a pathspec naming the unchanged
  file silently commits nothing for it. Apply edits, read every result, then stage and commit in a later call; confirm
  each intended path landed (`git show --stat HEAD`) before pushing.
- **Read committed content without mutating the tree:** use read-only `git show HEAD:<path>` (committed) or
  `git show ":<path>"` (staged) — never `git stash`, `git checkout`, or `git reset`, which revert or discard the
  in-progress working tree. `git stash` (no `--keep-index`) stashes staged + unstaged changes and resets to HEAD. Before
  any `stash`/`checkout`/`reset` in a run with uncommitted work, stop and confirm it is intended.

## Prohibited Terms in Commit Messages

**HARD RULE:** Never name prohibited or internal tokens (vendor codenames, internal project names, ticket-system
prefixes on the denylist, etc.) in commit messages, PR titles, or issue text — even when the commit's purpose is to
remove those tokens from files.

- Describe the change by **category**, not by token name: ✅
  `chore: 🔧 scrub internal vendor codenames from committed files` / ❌
  `chore: 🔧 remove ACME_INTERNAL and project-X from files`.
- Apply the same rule to PR descriptions, review comments, and issue bodies — any text that touches a hosted service.
- **Enforcement:** repo ships a prohibited-terms file (`.prohibited-terms`, `.denylist`, or similar gitignored config) →
  the `commit-msg` hook must read it and block any matching message. Verify that matching is wired in when installing or
  updating commit hooks.

## Post-Push: PR Sync

**HARD RULE:** After every push to a branch with an open PR, re-check the PR title and body against post-push state and
update if drifted. Push first, then sync — never the reverse; sole exception: a push that replaces the design corrects
the body's stale requirements first. Keep metadata and human input; everything else must match the branch, including
prompts or specs inside `<details>`. Route through `wk-gh` Step 4 for the footer gate. Drift detection, exception,
report format: [`references/pr-sync.md`](references/pr-sync.md).

## Post-CI-Fix Squash Offer

Surface `--amend` for single trivial follow-ups; offer batch squash when ≥3 `fix(ci):` commits with <50 lines net diff.
Never auto-squash — user must approve. Thresholds and rules:
[`references/ci-fix-squash.md`](references/ci-fix-squash.md).

## Post-Completion

Invoke `wk-learn commit`.
