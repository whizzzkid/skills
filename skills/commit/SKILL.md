---
name: wk-commit
description: >-
  Use for all git commit and push operations. Enforces conventional commits
  with a single emoji, mandatory commit signing and signature verification,
  Assisted-by trailers, strict hook and staging safety, safe push handling,
  and post-push PR sync.
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.22-093651'
  model:
    openai: gpt-5.6-terra
---

# Commit

## Commit Message Format

- **Format:** `<type>(optional scope): <emoji> subject` — conventional commit + **exactly one** emoji after `:`.
- **No stacking:** classifier beats action (`📌` > `🔧` pin; `⬇️` > `🐛` downgrade; `🛡️` > `✨` guardrail). Tie → pick
  the one a reader greps first.
- **Fallback:** `🤖` for mixed-bag, mechanical, or fully agent-authored commits with no single shape.

| Primary type | Emoji | Classifier | Meaning | Classifier | Meaning |
|--------------|-------|------------|---------|------------|---------|
| `feat` | `✨` | `🔧` | Config tuning / knobs | `🚧` | Work-in-progress (use sparingly) |
| `fix` | `🐛` | `📌` | Pin floating version | `🩹` | Small non-critical fix |
| `refactor` | `♻️` | `⬆️` | Version upgrade | `♿` | Accessibility |
| `docs` | `📝` | `⬇️` | Version downgrade | `🌐` | i18n / localization |
| `test` | `🧪` | `🦾` | Agentic tool / skill / hook | `🚸` | UX improvement |
| `chore` | `🔧` / `🗑️` | `🛡️` | Guardrail / validation / gate | `🚀` | Deploy / release |
| `ci` | `👷` | `🔒` | Security fix / hardening | `⏱️` | Latency / perf-specific |
| `revert` | `⏪` | `🔥` | Remove code / files / feature | `🔐` | Secrets / keys / credentials |
| `perf` | `⚡` | `🚨` | Fix lint / type / static warning | `🛞` | Reinventing wheel (flag review) |
| `style` | `🎨` | `💚` | Fix failing CI | `🧪` | Test-only commit |
| `build` | `🏗️` | `🎨` | Readability / polish | `🤖` | Fallback / mixed-bag |

- Always pass `-S` and messages via HEREDOC (or `git commit -S -F <file>` when running inside a login shell), then
  immediately verify `gpgsig` on `HEAD` before pushing:

```bash
git commit -S -m "$(cat <<'EOF'
feat(scope): ✨ description of the change

Optional body.

Assisted-by: <Tool/Agent Name> <version>
EOF
)"
```

## Trailers & Prohibited Terms

- **HARD RULE — `Assisted-by:` on every agent-created commit** in the trailer block. Fill from the running agent
  (tool + model/release; omit version if unknown, never invent). One line per contributing agent; omit only on purely
  human commits.
- **HARD RULE — closed trailer set; never copy a neighbour's.** `Assisted-by:` is the only trailer added on this
  skill's initiative. Add others only when explicitly directed — never inferred from sibling commits, history, or env
  vars. Skip `Co-authored-by:` for the current user when they match the PR author.
- **HARD RULE — never fabricate `Co-Authored-By:` emails.** Never guess `<login>@<company>`. When directed for the
  current user, use `$WK_SKILLS_EMPLOYEE_EMAIL` verbatim (unset → STOP). For others, use
  `<id>+<login>@users.noreply.github.com` only, or omit email if unknown.
- **HARD RULE — no prohibited/internal terms** (vendor codenames, internal project/service names, denylisted ticket
  prefixes) in commit messages, PR titles, or issue text — even when removing them. Describe by category instead.

## Commit Signing

- **HARD RULE — sign every commit; lifetime grants no exemption.** WIP, parking, local-only, and throwaway commits are
  all signed when made. Never pass `--no-gpg-sign`, `-n`, or `git -c commit.gpgsign=false`.
- **Pre-signing verification:** before a signed merge or rewrite, check `user.signingkey` and `ssh-add -L` in the exact
  execution shell (and with `git -C <worktree>` in linked/temp worktrees; materialize literal keys before file-taking
  probes).
- **Re-sign every commit a rewrite touches:** rebase, amend, cherry-pick, and squash drop signatures unless re-signed
  (`commit.gpgsign=true` or `-S`). When rewriting already-pushed commits (including trailer edits), enumerate and remap
  every external SHA reference (PR body, docs, comments) in the same task.
- **Post-commit signature verification:** verify raw `gpgsig` header — never rely on `git log --show-signature` / `%G?`
  alone, which falsely reports `"No signature"` when `gpg.ssh.allowedSignersFile` is unset in non-login shells (signed
  commits still verify server-side; never re-commit or delay push on that false alarm alone):

```bash
git cat-file -p HEAD | grep -q '^gpgsig ' || echo "UNSIGNED HEAD"
for c in $(git rev-list <base>..HEAD); do
  git cat-file commit "$c" | grep -q '^gpgsig' || echo "UNSIGNED $c"
done
```

- **HARD RULE — on signing failure, probe the login shell before touching or proposing any config change.** Signing
  config often arrives via `GIT_CONFIG_PARAMETERS` / `GIT_CONFIG_COUNT` exported only in the user's login profile.
  1. Test presence only (never print values) in direct vs. login shell, and check loaded agent keys:
     ```bash
     "$SHELL" -lic '[[ -n "${GIT_CONFIG_PARAMETERS:-}${GIT_CONFIG_COUNT:-}" ]]' && echo set
     ssh-add -l
     git config user.signingkey; ssh-add -L
     ```
  2. Set only in the login shell → run the commit/push via `"$SHELL" -lic '...'` passing the message via
     `git commit -S -F <file>`.
  3. SSH signing (`gpg.format=ssh`) error `Couldn't find key in agent?` with key configured but absent from
     `ssh-add -L` → agent rotated/unloaded the key; ask the user to re-add that key to the agent, not edit git config.
  4. Still failing → stop and ask the user to check their GPG/SSH agent.
- **HARD RULE — never write `git config --global` or ask the user to edit git config to fix signing.** Global writes
  shadow env-delivered `GIT_CONFIG_PARAMETERS` and persist destructively.

## Staging Discipline

- **Explicit paths when untracked files exist:** never stage a directory or `git add -A` when unowned untracked files
  exist. Stage generated artifacts individually; delete handoff docs in the same commit; exclude ephemeral plans
  (`docs/plans/`). Verify staged set before grouped commits: `git diff --cached --name-only`.
- **Re-stage edited files:** hooks inspect the staged snapshot, not the working tree. Re-run `git add <file>` after
  editing a staged file. Detect drift:
  `comm -12 <(git diff --name-only | sort) <(git diff --cached --name-only | sort)`.
- **HARD RULE — never batch Edit/Write with `git add`/`git commit` in parallel.** Apply edits, verify results, then
  stage and commit in a later call. Confirm landed paths with `git show --stat HEAD` before pushing.
- **Read committed/staged state read-only:** use `git show HEAD:<path>` or `git show ":<path>"`. Never run
  `git stash` (without `--keep-index` it stashes staged + unstaged work and resets to HEAD), `git checkout`, or
  `git reset` with uncommitted work without user confirmation.

## Hooks & Exit Status

- **HARD RULE — never bypass hooks:** `--no-verify`, `LEFTHOOK=0`, `HUSKY=0`, `SKIP=<hook>`, and `core.hooksPath`
  overrides are forbidden on commit and push. Satisfy failing gates; reproduce and fix in-reach failures (own commit if
  pre-existing); escalate only out-of-reach blockers. **Never hand a failing push back to the user** to run in their
  shell (the same hook runs there).
- **Never pipe or truncate gate/state-changing commands before `&&`:** covers validation gates, `git commit`,
  `git push`, `git switch`, and `git pull`. `<cmd> | tail -N && next` hides hook errors and masks exit codes with `0`.
  Run `git commit` and `git push` standalone (or under `set -euo pipefail`), confirm `git rev-parse HEAD` advanced, and
  treat an absent `[branch sha]` line as failure.
- **Mise repos** (`.mise.toml`/`.tool-versions`): push as `mise exec -- git push` (never
  `eval "$(mise activate bash)"`).
- **Stale bundle hook failure** (`GemNotFound` / `Bundler::GemNotFound` / `Could not find gem`): run `bundle install`,
  retry push once, else escalate.

## Pushing & Post-Push

- **Push after every commit** unless told not to. Never end a turn between commit and push, or between an authorized
  first push and `wk-pr`.
- **Pre-push hooks note:** when pre-push hooks run, emit a one-line note before `git push` that hooks may take ~30s,
  then report the result on return.
- **First push of a new branch:** detect upstream first:
  ```bash
  git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null \
    || echo "no upstream — first push: push if authorized, else confirm"
  ```
  - **Authorized** (implementation task under `wk-workflow`, repo mandate, or explicit publish ask) → push without
    asking, then invoke `wk-pr`.
  - **Confirm only** in exploratory/spike sessions.
- **Push blocked / rejected:** report branch protection, missing upstream, or rejection explicitly — never silently
  skip. On regular-push rejection, tell the user and ask how to proceed; never auto-force-push.
- **SSH-agent push refusal** (`sign_and_send_pubkey: signing failed`, `agent refused operation`,
  `communication with agent failed`): run `ssh-add -l` first.
  - Multiple keys for the host → write this machine's public half to a temp file (`ssh-add -L | command grep '<label>'`)
    and retry once via `GIT_SSH_COMMAND="ssh -o IdentitiesOnly=yes -i <tmp.pub>" git push`. Never edit
    `$HOME/.ssh/config` or git config.
  - Single key or pinned retry still refused → stop and ask user to unlock/restart their SSH agent.
  - **Never chain transport workarounds:** global `url.<ssh>.insteadOf https://<host>/` silently rewrites HTTPS back to
    SSH (`git ls-remote --get-url <url>`); userinfo URLs (`https://<user>@<host>/...`) dodge the rewrite but break the
    `gh` credential helper.
- **Regular `git push` by default.** Never `--force`; use `--force-with-lease` only on explicit request or authorized
  rewrite. If classifier-blocked, surface exact command for one-time approval (or push to a new branch if declined).
- **Non-fast-forward rejection:** capture `OLD=$(git rev-parse @{u})`, `git fetch`, test
  `git merge-base --is-ancestor "$OLD" @{u}` and `git cherry @{u} HEAD`:
  - Ancestor + no `-` lines → `git pull --no-rebase`, then push.
  - Rewritten upstream → never merge or force-push; replay only unpushed commits.
- **HARD RULE — post-push PR sync:** after pushing to a branch with an open PR, diff PR title/body against post-push
  state and update via `wk-gh` (including its outbound footer gate) if drifted. Push first, sync second; preserve human
  sections.
- **Post-CI squash offer:** offer `--amend` for a single trivial follow-up; offer batch squash at ≥3 `fix(ci):` commits
  with <50 lines net diff. Never auto-squash.
