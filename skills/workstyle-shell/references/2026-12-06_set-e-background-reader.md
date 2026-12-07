---
class: principle
skill: wk-workstyle-shell
date: 2026-12-06
---

# Sourced files must survive the caller's `set -e`; heredoc bodies must not contain their terminator

- **Rule:** In a file sourced by login shells (or any library function), guard every call whose non-zero is the
  designed path with `|| :` — `wait` on a killed background reader, `kill` on an already-exited watchdog. Never end
  a function with `[ cond ] && cmd`. Test by sourcing under `set -e` in `dash`/`sh`, `bash`, and `zsh`, both directly
  and inside `$(…)`, then drop one guard to prove the test goes red. Separately, never let a heredoc body contain a
  line equal to its delimiter; write generated text to a file, or pick a delimiter the payload cannot contain.
- **Why:** A loader reading a FIFO through a background `cat` plus a watchdog worked interactively but ended `set -e`
  callers under dash and zsh. bash hid it because the call went through `$(…)`, where non-POSIX bash does not
  inherit errexit. A nested `EOF` inside an outer `<<'EOF'` heredoc carrying Python closed the outer heredoc early.
- **Verified:** Driven on macOS (`dash`, `/bin/sh` = bash 3.2 POSIX mode, bash 3.2, zsh 5.9) with `sh -ec '. lib; fn'`:
  - Unguarded `wait "$reader"` after `kill "$reader"` → rc 143 directly in all four; inside `$(…)` rc 143 in dash,
    sh, zsh, but rc 0 in bash (body reached).
  - `( sleep 0 ) & p=$!; wait "$p"; kill "$p"` → rc 1 under `dash -e`.
  - Function ending `[ -n "$unset" ] && printf …` → rc 1 directly in all four; inside `$(…)` rc 0 only in bash.
  - Guarded variants (`|| :`, `if …; then …; fi`) → rc 0 everywhere — the mutation pair.
  - Outer `<<'EOF'` whose body holds a line `EOF` → bash rc 2, `unexpected EOF while looking for matching`; the
    remaining body lines were parsed as shell code.
- **Ownership:** Filed as `skill: wk-bash`; no such skill or `skills/bash/` directory exists. Routed by subject to
  `wk-workstyle-shell`, which owns the `set -e` status-capture and heredoc rules, as earlier `bash/` learnings were.
- **Where:** `SKILL.md` → Rules → Heredoc sub-bullet, and the sourced-file `set -e` bullet after the `|| rc=$?`
  rule; README Rules at a Glance mirrors both.
