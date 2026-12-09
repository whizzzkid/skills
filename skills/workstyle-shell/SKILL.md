---
name: wk-workstyle-shell
description: >-
  Shell scripts and compound ad-hoc commands (bash/sh/zsh) — `set -euo pipefail`, quote
  every variable, `local` in functions, `[[ ]]` over `[ ]`, heredocs over echo
  chains, named constants, capability-probing over parsing error text.
  Auto-invoked on shell edits and multi-step command composition; shellcheck config wins.
argument-hint: '[scan|check <path>]'
allowed-tools:
  - Read
  - Glob
  - Grep
model: haiku
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2026.12.09-190243"
  internal: false
  model:
    openai: gpt-5.6-luna
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Workstyle — Shell (bash/sh)

Enforces safe, idiomatic shell conventions on every shell file and compound
ad-hoc command the agent writes. Part of the `wk-workstyle` family. **Project settings are
authoritative — this skill fills gaps only, never overrides.** When a
linter/formatter config governs a rule below, that config wins; see
`wk-workstyle` Step 0 for the project-style-authority probe.

## When to Use

Auto-invoked for shell-script edits and multi-step command composition. Trigger contexts:

- Writes or edits a `.sh` file, bash/sh script, or bin script with a shell shebang.
- Composes a compound or multi-step bash/sh/zsh command.

Manual: `/wk-workstyle-shell scan` (full working tree) · `/wk-workstyle-shell check <path>` (one file).

## Rules

- **`set -euo pipefail`** at the top of every script.
- **Quote every variable** — `"$var"` not `$var`. Unquoted variables split on whitespace.
- **`local`** for all variables inside functions.
- **`[[ … ]]`** over `[ … ]` in bash. In a bats test body, end any `[[ ]]` that is not the last command in `|| false`
  (bash 3.2 exempts it from errexit; `wk-workstyle-testing`).
- **Heredoc** for multi-line strings; avoid concatenated `echo` chains.
  - **Never let a heredoc body contain its own terminator line.** The first body line equal to the delimiter closes
    it; every later line runs as shell code (`unexpected EOF while looking for matching`, or it silently executes).
    Generated text (Python, a nested script, a payload quoting a heredoc) → write it to a file first; a heredoc that
    must stay → use a delimiter the payload cannot contain (`<<'PYEND'`) and grep the body for it before running.
- **Named constants** for magic values at the top of the script.
  - **Never give a `readonly` constant a name anything later assigns.** An env prefix (`VAR=x cmd`), `local VAR`,
    `for VAR in`, and `read VAR` are all assignments; on a readonly name each is a runtime error (`VAR: readonly
    variable`) that `bash -n` and shellcheck both pass. Name the pin distinctly (`readonly TOOL_PIN=…`, then
    `TOOL_VERSION="$TOOL_PIN" cmd`), or `export` the constant itself. (Without `set -e`, `local VAR` fails and the
    function silently keeps the readonly value.)
- **A new script must reach the lint gate and run once for real.** Confirm the project's shell-lint run read it (its
  file count rises, or lint the path directly); a gate that globs fixed directories skips a new root-level file while
  still reporting clean. Run a new install/bootstrap script end to end once on a clean host (lint and `bash -n` miss
  runtime-only errors).
- **`printf '%s'` over `echo` for any captured payload** — `echo` interprets `\r`/`\n`/`\t` and corrupts structured text; prefer a direct pipe.
- **One-line comment above each function** in scripts with ≥3 functions — describe what it does and any non-obvious
  output format (e.g. `# Returns the OS name lowercased for package lookup`). Function names lack type
  signatures/docstrings, so this is the only signal about inputs, side effects, and output shape. Single-/two-function
  scripts may skip it.
- **Capture a non-zero exit with `|| rc=$?`, never `cmd; rc=$?`.** Under `set -e`, the `;` separator does not suppress
  `errexit` — a command that exits non-zero terminates the script before the `rc=$?` assignment runs. Only `||`
  suppresses `errexit` on its left operand. Initialize `rc=0` first, then `cmd || rc=$?`. Flag any `cmd; rc=$?` (any
  variable name) in a `set -e` script.

  ```bash
  rc=0
  http_code=$(helper ...) || rc=$?   # captures 2 instead of exiting
  ```

- **A sourced file or library function must survive its caller's `set -e`.** Login-shell profiles and libraries run
  inside shells you don't control, so every by-design non-zero is an abort there:
  - Guard each call whose failure is the designed path with `|| :` and a comment — `wait` on a reader you killed
    returns 143 (128+SIGTERM); `kill` on an already-exited watchdog returns 1. Errexit fires first, so a trailing
    `return 0` never runs. Any other call keeps its status.
  - Never end a function with `[ cond ] && cmd` — a false `cond` becomes the function's non-zero return. Use
    `if …; then …; fi`.
  - Test it: source under `set -e` in every target shell (`dash`/`sh`, `bash`, `zsh`), calling it both directly and
    inside `$(…)`; then drop one guard and confirm the test goes red. Non-POSIX `bash` does not inherit errexit in
    `$(…)`, so a broken loader passes there and aborts under `dash`, `zsh`, and bash's own `sh` mode.

- **Register a cleanup trap the moment you create a temp file or dir** — `trap
  'rm -rf "$tmp"' EXIT INT TERM`, in the same commit, never deferred to a later
  fix. An `EXIT`-only trap leaks the tempfile on Ctrl-C and on CI cancellation;
  cover `INT`/`TERM` too. Pair with the `local`-scope rule below.
- **Important — an EXIT trap cannot see a `local` variable; apply this while writing the `trap`, not at review.** A
  script-scope `trap '... "$f" ...' EXIT` runs after functions return, so a `local f` set inside a function is out of
  scope at trap time:
  - Under `set -u` → the trap aborts with `f: unbound variable` *after* the output printed: correct output, non-zero
    exit, every happy-path test fails.
  - Without `set -u`, or behind `${f:-}` → expands empty; the tempfile silently leaks, on SIGINT/SIGTERM too.
  - **Authoring check:** every variable a trap body names is declared at script scope (init `""`) before the first
    function. Register the trap once at script scope; one cleanup function owns every resource (or iterates a global
    array). Flag any trap referencing a variable that is `local` where it's assigned.
- **Never guard with `${VAR:?msg}` when an `EXIT` trap is registered.** On bash
  3.2 (macOS default), an `EXIT` trap firing on a `:?` expansion failure resets
  `$?` to `0` before the trap body runs → the script exits `0` and the guard
  silently passes. Works on bash 4/5 (Linux CI), fails silently on macOS. Use an
  explicit check instead:

  ```bash
  if [[ -z "${VAR:-}" ]]; then echo "VAR is required" >&2; exit 1; fi
  ```

- **Presence-check with a test builtin, never a value expansion.** `${VAR:-x}` /
  `${VAR-x}` substitutes the default only when the var is *unset* — on the set path it
  emits the value. `${VAR:+yes}${VAR:-NO}` reads like a ternary but is two independent
  expansions, so the common (set) path writes a live secret verbatim to the transcript.
  Treat any `${SECRET:-` / `${SECRET-` on a line reaching stdout/stderr as a disclosure
  requiring rotation. Never put a secret on an argv `ps` can read.

  ```bash
  [ -n "$VAR" ] && echo set || echo unset                      # presence
  printf '%s:%s\n' "${#VAR}" "$(printf %s "$VAR" | shasum | cut -c1-8)"   # fingerprint
  ```

- **Zsh/bash portability:** every command must work under both zsh and bash. Seven
  critical traps (word-splitting, indirect expansion, PIPESTATUS, glob qualifiers,
  reserved variables, ANSI-C quotes inside double quotes, unquoted leading `=` words) plus bash 3.2 targeting for macOS hooks.
  Details: [`references/zsh-bash-portability.md`](references/zsh-bash-portability.md).
  - **Very important:** never name a variable `path`, `cdpath`, `fpath`, `manpath`, or `module_path` — zsh ties each
    to its uppercase twin, so `path=$(…)` in a loop wipes `PATH` and every later command fails `command not found`.
    Never assign `status` either (zsh read-only: the assignment aborts). Use role-specific names (`doc_path`, `rc`);
    non-trivial loop → write a `bash` script file and run it with `bash`.
    - **Applies to every recipe you write down**, not only commands you run: a fenced block in a skill, reference, or
      doc that an agent may execute is a zsh command. Grep the edited fence for these names before committing.
  - **HIGHER-PRIORITY: never rely on an unquoted parameter to split.** zsh never word-splits `$var`, in any position.
    - **Command in a string:** `g="git -C dir"; $g add` makes the whole string the command name (`no such file or
      directory`, rc 127). Use an array (`g=(git -C dir); "${g[@]}" add`) or a function; a multi-step repro → a
      `bash` script file.
    - **Row into fields:** `set -- $r` sets one positional, so every per-row call gets one malformed argument. Read
      fields with `read -r a b <<< "$r"`, or loop rows with `while read -r a b; do …; done` over a pipe or heredoc.
  - **Replay a foreign snippet under its own interpreter.** Verifying a CI step or another tool's script → run it
    verbatim via `bash -c` (or its declared shell), never in the agent's login shell, and swap platform-specific tools
    for the CI host's equivalent (`stat -c` vs `stat -f`). (A zsh replay of an unquoted `for e in $LIST` loops once:
    a false failure blamed on the script under test.)
- **A faked `HOME` also unsets what outranks it — one-off repros included.** XDG-aware tools resolve `XDG_*` before
  `HOME`, so a set `XDG_CONFIG_HOME` sends a scratch-`HOME` run's writes into the real config dir. Run it as
  `env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME -u XDG_RUNTIME_DIR HOME="$tmp" cmd`, then
  list the real target dir to confirm nothing landed. Test helpers: `wk-workstyle-testing`'s faked-`HOME` rule.
- **Important — a state check that exits non-zero is `unknown`, never clean.** Ad-hoc checks included: a command that
  fails before reading anything prints nothing, and empty stdout reads as "none found" (`git stash list` on a bare git
  dir exits 128 → misread as "no stash"). Branch on the status first (`out=$(cmd) || …`); prefer a probe with no unmet
  precondition. Details: [positive controls](references/shell-traps.md#positive-control-rule).
- **sed/awk/perl/grep/printf trap catalog:** silent-failure traps in common shell tools —
  BSD operand order, PCRE in ERE, awk exit overwrite, awk side-file operand leak, sed portability, perl `\s*$`
  eating newlines, grep flag conflicts, pipeline verdict loss, fallback traps, positive controls.
  Full catalog: [`references/shell-traps.md`](references/shell-traps.md).

## Apply or Report

- **Auto-fixable** (mechanical) → apply silently, note in the commit message.
- **Requires judgment** → surface as a suggestion before committing: what the
  finding is, where, and a concrete fix sketch.
- **Conflicts with project config** → suppress; never fight the linter.

## Post-Completion

Invoke `wk-learn workstyle-shell`.
