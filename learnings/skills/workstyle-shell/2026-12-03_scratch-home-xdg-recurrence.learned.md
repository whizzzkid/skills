---
skill: wk-workstyle-shell
date: 2026-12-03
type: correction
severity: medium
verified-against-source: yes
---

An ad-hoc fake-HOME repro wrote into the real config dir, and zsh didn't split a command held in a string.

**What happened:** To try a script under a scratch `HOME`, the agent ran an inline zsh command:

- It stored a git command in a string, `g="git --git-dir=… -c …"`, and called it as `$g add …`.
- zsh doesn't word-split unquoted variables, so every call failed with "no such file or directory" and the setup never
  ran.
- The script under test then wrote its archive into the real `$HOME/.config/<tool>`. It resolves `XDG_CONFIG_HOME` before
  `HOME`, and the agent's shell had `XDG_CONFIG_HOME` set.

The test suite was safe because its helper scrubs the XDG variables. Only the inline one-off missed that.

**Root cause:** The fake-HOME rule was applied only to the test suite, not to one-off repro commands. Inline repros ran
in zsh, the agent's login shell.

**Suggested fix:**

- Any fake-`HOME` run, including a one-off, must also clear every `XDG_*` variable: `env -u XDG_CONFIG_HOME -u
  XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME HOME=…`.
- Write multi-step repros as a bash script file and use arrays for commands, never a command in a string.
- After any repro, list the real target dir to confirm nothing landed there.
