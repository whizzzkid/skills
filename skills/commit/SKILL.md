---
name: wk-commit
description: >-
  Use for all git commit and push operations. Enforces conventional commits
  with a single emoji, Assisted-by trailers, strict hook and staging safety,
  safe push handling, and post-push PR sync.
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# Commit

## Commit Message Format

- **Format:** `<type>(optional scope): <emoji> subject` — conventional commit + exactly one emoji after `:`.
- **No stacking:** classifier beats action (`📌` > `🔧` pin; `⬇️` > `🐛` downgrade; `🛡️` > `✨` guardrail). Tie → pick
  the one a reader greps first.
- **Fallback:** `🤖` for mixed-bag, mechanical, or fully agent-authored commits with no single shape.
- **Quick map:** `feat ✨` · `fix 🐛` · `chore 🔧` · `docs 📝` · `refactor ♻️` · `test ✅` · `ci 👷` · `perf ⚡` ·
  `revert ⏪` · classifiers: `📌` pin, `⬆️` upgrade, `⬇️` downgrade, `🛡️` guardrail, `🔥` remove.
- Always pass messages via HEREDOC:

```bash
git commit -m "$(cat <<'EOF'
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

- Never pass `--no-gpg-sign`, `-n`, or `git -c commit.gpgsign=false` (no WIP/parking exemption). Re-sign commits
  touched by rewrites; verify via raw `gpgsig` header (`git cat-file -p HEAD`).

## Staging Discipline

- **Explicit paths when untracked files exist:** never stage a directory or `git add -A` when unowned untracked files
  exist. Stage generated artifacts individually; delete handoff docs in the same commit; exclude ephemeral plans.
- **Re-stage edited files:** hooks inspect the staged snapshot, not the working tree. Re-run `git add <file>` after
  editing a staged file. Detect drift:
  `comm -12 <(git diff --name-only | sort) <(git diff --cached --name-only | sort)`.
- **HARD RULE — never batch Edit/Write with `git add`/`git commit` in parallel.** Apply edits, verify results, then
  stage and commit in a later call. Confirm landed paths with `git show --stat HEAD` before pushing.
- **Read committed/staged state read-only:** use `git show HEAD:<path>` or `git show ":<path>"`. Never run
  `git stash`, `git checkout`, or `git reset` with uncommitted work without user confirmation.

## Hooks & Exit Status

- **HARD RULE — never bypass hooks:** `--no-verify`, `LEFTHOOK=0`, `HUSKY=0`, `SKIP=<hook>`, and `core.hooksPath`
  overrides are forbidden on commit and push. Satisfy failing gates; reproduce and fix in-reach failures (own commit if
  pre-existing); escalate only out-of-reach blockers.
- **Never pipe or truncate commit/push/gate output before `&&`:** `| tail -N` hides hook errors and masks exit codes
  with `0`. Run `git commit` and `git push` standalone (or under `set -euo pipefail`), confirm `git rev-parse HEAD`
  advanced, and treat an absent `[branch sha]` line as failure.
- **Mise repos** (`.mise.toml`/`.tool-versions`): push as `mise exec -- git push` (never
  `eval "$(mise activate bash)"`).
- **Stale bundle hook failure** (`GemNotFound`): run `bundle install`, retry push once, else escalate.

## Pushing & Post-Push

- **Push after every commit** unless told not to. Never end a turn between commit and push, or between an authorized
  first push and `wk-pr`.
- **First push of a new branch:** push without asking when authorized (implementation task under `wk-workflow`, repo
  mandate, or explicit publish ask); confirm only in exploratory/spike sessions.
- **Regular `git push` by default.** Never `--force`; use `--force-with-lease` only on explicit request or authorized
  rewrite. If classifier-blocked, surface exact command for one-time approval (or push to a new branch if declined).
- **Non-fast-forward rejection:** capture `OLD=$(git rev-parse @{u})`, `git fetch`, test
  `git merge-base --is-ancestor "$OLD" @{u}` and `git cherry @{u} HEAD`:
  - Ancestor + no `-` lines → `git pull --no-rebase`, then push.
  - Rewritten upstream → never merge or force-push; replay only unpushed commits.
- **HARD RULE — post-push PR sync:** after pushing to a branch with an open PR, diff PR title/body against post-push
  state and update via `wk-gh` if drifted (push first, sync second; preserve human sections).
- **Post-CI squash offer:** offer `--amend` for a single trivial follow-up; offer batch squash at ≥3 `fix(ci):` commits
  with <50 lines net diff. Never auto-squash.
