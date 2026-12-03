---
class: principle
source: learnings/skills/workstyle-shell/2026-12-03_scratch-home-xdg-recurrence.learned.md
date: 2026-12-03
skill: wk-workstyle-shell
---

# Faked-HOME repros unset XDG; commands live in arrays, never strings

- **Rule:** Any faked-`HOME` run, a one-off repro included, unsets every `XDG_*` override
  (`env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME -u XDG_RUNTIME_DIR HOME=…`), then lists
  the real target dir to confirm nothing landed. Never hold a command in a string: use an array
  (`g=(git -C dir); "${g[@]}" add`) or a function; a multi-step repro goes in a `bash` script file.
- **Why:** An inline zsh repro stored a git command in a string and called `$g add`. zsh does not split it, so every
  call failed (`no such file or directory: git …`, rc 127, verified) and the setup never ran. The script under test
  then wrote into the real config dir, because it resolves `XDG_CONFIG_HOME` before `HOME` and the shell had it set.
  The test suite was safe (its helper scrubs `XDG_*`); only the one-off missed it.
- **Classification:** `principle`, two parts.
  - Faked `HOME`: `partial`. The 2026-12-02 `wk-workstyle-testing` rule covers test helpers only, so this is a scope
    extension to ad-hoc commands, not an escalation.
  - Command in a string: re-violation of the installed (2026-10-30) word-splitting rule, which already covered
    "any position". Escalated one rung, `CRITICAL` → `HIGH-PRIORITY`, in `zsh-bash-portability.md`. The
    command-position case is now stated in `SKILL.md`, not only behind the reference pointer.
- **Where:** `SKILL.md` → Rules (faked-`HOME` bullet; Zsh/bash portability sub-bullet);
  [`zsh-bash-portability.md`](zsh-bash-portability.md) word-splitting trap; README Rules at a Glance.
