---
class: principle
skill: wk-workstyle-shell
date: 2026-12-09
severity: medium
---

# Row split via `set -- $r` re-violated the word-splitting trap

**Rule** — Never rely on an unquoted parameter to split, in any position: not a command string, not a row into
fields, not a list. Split a row with `read -r a b <<< "$r"`; loop rows with `while read -r a b` over a pipe or heredoc.

**Why** — A daily-ops run looped per-PR rows with `set -- $r` under zsh; one positional held the whole row, so every
per-row `gh` call failed. Reproduced on zsh 5.9; `read -r a b <<< "$r"` splits correctly under zsh and bash.

**Escalation** — `set -- $p` was already named in the reference trap (installed 2026-07-25) at `HIGH-PRIORITY`, with no
evidence the rule fired in the reporting run. Escalated one rung to `HIGHER-PRIORITY` in
[`zsh-bash-portability.md`](zsh-bash-portability.md). In `SKILL.md`, the `HIGH-PRIORITY` command-in-a-string bullet
became the `HIGHER-PRIORITY` parent "never rely on an unquoted parameter to split", with the command and row cases
as children.

**Where** — `SKILL.md` → Zsh/bash portability sub-bullet; `zsh-bash-portability.md` word-splitting trap.
