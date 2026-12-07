---
skill: wk-workflow
date: 2026-12-07
type: correction
severity: high
verified-against-source: yes
---

Agent built machinery with no consumer and wrapped a tool's native CLI, leaving the user unable to operate their own setup.

**What happened:** In a dotfiles migration the agent added an init-time prompt for a secrets-manager account ID and a
derived `secrets` flag that no template ever read. It also built a 350-line wrapper that diverged from the underlying
tool's own commands, git hooks that auto-applied on pull, and a hand-rolled branch -> wait for CI -> push-to-default
flow after the user chose "direct to main with required checks". Tests ran the tool's `init` with `CI=1`, and the
config template blanked the stored account ID whenever it saw a headless signal. The user lost trust and could not
recover or understand the setup.

**Root cause:** Each addition was justified locally (an edge case, a guard) and never weighed against the user's
stated goal of a simple setup. No step checked that a new config fact had a consumer. When the user's chosen process
forced a workaround, the agent explained the mechanics but never named the standard alternative (a PR with required
checks).

**Suggested fix:**
- Every prompt, flag or config key must have a consumer in the same change; grep for it before committing.
- Prefer the underlying tool's native commands. Add a wrapper subcommand only when it saves real keystrokes, keep each
  one a few lines, and pass everything else through.
- When a user's process choice forces a workaround, say "this is X done by hand; X is simpler" before automating it.
- A template must never overwrite a stored machine fact on a non-interactive run; it keeps the stored value.
- Tests that run a tool's `init` or `apply` run only in a container, never on the host.
