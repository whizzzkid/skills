---
skill: wk-pr-merge
date: 2026-12-23
type: gap
severity: low
verified-against-source: yes
---

The merge permission preflight never runs under zsh when the project has no `.claude/settings*.json`

**What happened:** The Step 6 preflight grep names a user settings file and an unquoted project glob. With no matching
project file, zsh aborted the command with `no matches found`, so the user settings file was not searched either. The
agent could not tell whether a merge allow rule existed.

**Root cause:** zsh treats an unmatched glob as an error and does not start the command; bash passes it through as a
literal. The step assumes bash behavior.

**Suggested fix:** Search the directories instead of a glob, for example
`command grep -rE --include='settings*.json' 'gh pr merge' "$HOME/.claude/settings.json" .claude`, and treat only
exit code 1 as "no rule"; exit code 2 means the check did not complete.
