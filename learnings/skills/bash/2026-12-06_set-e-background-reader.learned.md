---
skill: wk-bash
date: 2026-12-06
type: gap
severity: medium
verified-against-source: yes
---

A sourced profile that kills a background reader must guard every `wait` and `kill` with `|| :`, and test it under `set -e` in dash, bash and zsh.

**What happened:** A loader that reads a FIFO via a background `cat` plus a watchdog worked in an interactive shell, but returned non-zero and ended `set -e` shells in dash and zsh. `wait` on the killed reader returned 143, and `kill` on the already-finished watchdog failed. bash hid it, because it does not inherit errexit inside `$(...)`.

**Root cause:** Reproduced and fixed by tracing with `sh -x`: both calls fail by design in the normal path. A trailing `return 0` is never reached once errexit fires. A `[ x ] && printf` as the last statement of a function is also a non-zero return.

**Suggested fix:** For files meant to be sourced by login shells, add a `set -e` source test per shell (sh, bash, zsh) and mutation-check it. Also, never nest a heredoc terminator (`EOF`) inside a bash heredoc carrying Python or other generated text; write the script to a file with a distinct delimiter such as `PYEND`.
