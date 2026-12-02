---
skill: wk-env
date: 2026-12-02
type: correction
severity: high
verified-against-source: yes
---

The input-rewriting Bash hook keeps coming back because the hook manifest still declares it and the installer re-adds it.

**What happened:** The earlier learning about the `source $HOME/.claude/profile.sh` PreToolUse Bash hook (it rewrites
`tool_input.command`, so the auto-mode classifier refuses a verdict on every reviewed Bash call) was distilled, but
the hook was never removed from `scripts/hooks-manifest.json`. Removing it from `$HOME/.claude/settings.json` by hand only
lasts until the next `scripts/install-skills.sh` run: in one session it was removed twice and reappeared twice, and
every non-read-only Bash call needed a second round trip.

**Root cause:** `scripts/register-hooks.sh` adds every manifest entry whose exact command string is missing from the
settings file and has no way to remove an entry. The manifest's first `PreToolUse` entry is still the rewrite hook
(confirmed by reading both files). Distillation updated skill prose but not the manifest, which is the artifact that
actually installs the hook.

**Suggested fix:**
- Delete the rewrite-hook entry from `scripts/hooks-manifest.json`.
- Teach `scripts/register-hooks.sh` to remove retired hooks: for example a `_retired` list of exact command strings
  that it deletes from every event bucket (dropping buckets left empty), with a test that a retired entry already in
  a settings file is removed and the rest are left intact.
- Load profile env without mutating commands: the Bash tool already starts from the login shell profile; wk-env can
  source the profile itself only when it finds a missing variable.
- When distilling a learning whose fix is a config or manifest change, make that change in the same pass; a prose-only
  distillation of an installer bug leaves the bug installed.
