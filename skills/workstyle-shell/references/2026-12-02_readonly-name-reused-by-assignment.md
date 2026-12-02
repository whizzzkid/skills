---
class: principle
skill: wk-workstyle-shell
date: 2026-12-02
---

# A `readonly` constant's name must never be reassigned, including by an env prefix

- **Rule:** Never give a `readonly` constant a name that any later statement assigns. An env prefix
  (`VAR=x cmd`), `local VAR`, `for VAR in`, and `read VAR` are all assignments. Name the pin distinctly
  (`readonly TOOL_PIN=…`, then `TOOL_VERSION="$TOOL_PIN" cmd`), or `export` the readonly constant itself.
  When adding a script, prove the shell-lint gate read it (file count rises, or lint the path directly)
  and run a new install/bootstrap script end to end once.
- **Why:** Following the named-constants rule, a script declared a pinned version `readonly` under the
  same name the child installer reads, then passed it as an env prefix. Bash aborted at runtime with
  `VAR: readonly variable`; `bash -n` and shellcheck were both clean, so only an end-to-end run caught it.
  Separately, the repo lint script globbed fixed directories, so the new root-level script was never
  linted and the reported file count did not move.
- **Verified:** `set -euo pipefail; readonly X=1; X="$X" env` → `X: readonly variable`, rc=1 (bash 3.2 and
  zsh, which reports `read-only variable: X`). `bash -n` rc=0; shellcheck 0.11 rc=0. `export X` on the
  readonly passes it to the child fine. Without `set -e`, `local X=2` inside a function prints the error
  and the function silently keeps the readonly value.
- **Where:** `SKILL.md` → Rules → Named constants sub-bullet, plus the new-script lint/run bullet.
