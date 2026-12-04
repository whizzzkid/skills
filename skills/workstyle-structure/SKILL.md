---
name: wk-workstyle-structure
description: >-
  Code layout, functions, conditionals, control flow — imports-at-top, guard
  clauses, max nesting depth 3, single-responsibility, no nested, multi-line, or
  in-argument ternaries, no magic numbers/strings, no boolean-trap params, no commented-out code, and a
  duplication threshold that triggers wk-refactor. Auto-invoked on any function
  body / branching / layout edit; project linter wins.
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
  version: "2026.12.04-001809"
  internal: false
  model:
    openai: gpt-5.6-luna
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Workstyle — Layout & Structure

Enforces code layout and structural quality for every function body, branch, and file the agent writes. Part of the `wk-workstyle` family. **Project settings are authoritative — this skill fills gaps only, never overrides.** When a linter/formatter config governs a rule below, that config wins; see `wk-workstyle` Step 0 for the project-style-authority probe.

## HARD RULE — build the smallest complete change

Before writing code, state the ask in one line — `Building: <exactly what was asked>. Skipping: <extras>.` —
then build only that. Then take the first option that fully works:

1. Not asked for → don't build it. Name what you skipped in one line.
2. **Important:** existing helper, component, or pattern in this codebase (test helpers included) → reuse it the
   way callers do.
3. Standard library or platform feature → use it, even if a popular package exists.
4. Already-installed dependency → use it. "Installed" means present in a manifest or lockfile you have seen —
   never assume it. Never add a package for what ~20 lines of stdlib code covers.
5. Otherwise → the minimum code that works.

- One request, one path: a loader, client, or parser reads one source in one format. Search paths,
  env-var overrides, merged defaults, version shims, fallbacks, and plugin points are extras → list
  them on the `Skipping:` line instead of building them.
- A function beats a class; a class beats a framework. No abstraction for a single caller.
- **HARD RULE — never cut:** validation at trust boundaries, error handling that prevents data loss,
  security, accessibility, anything the user asked for.

## When to Use

Auto-invoked whenever the agent writes or edits a function body, branching logic, or file layout. Trigger contexts:

- Writes or edits a function body, branching logic, control flow, import block, or overall file layout.
- Adds or restructures conditionals, loops, or guard clauses in any language.
- Pastes or rewrites a block that resembles existing code (duplication probe).
- Introduces literals, flags, or boolean parameters into a function signature or body.

Manual: `/wk-workstyle-structure scan` (full working tree) · `/wk-workstyle-structure check <path>` (one file).

## Rules

### Layout

- **Column width 120.** Wrap lines that exceed 120 characters.
  If `.editorconfig` or a linter sets a different value, use that.
- **Spaces, not tabs.** Two-space indent for general languages;
  four spaces for Python (PEP 8). If the project uses tabs (Go,
  Makefile), follow the project.
- **Imports / requires / uses at the top.** Group and sort:
  standard library first, then third-party, then local. A blank
  line between each group. Never scatter imports mid-file.

### Structure

- **Ternaries: one level, one line, never inside a call argument.**
  A nested, line-spanning, or argument-embedded ternary → hoist the
  choice into a statement: a default value plus a plain `if` override
  (where the language rules permit reassignment), `if/else`, or an
  early return. Applies to a two-way choice too (non-nesting alone is
  not a pass; a wrapped or embedded ternary hides the branch).
- **Guard clauses first.** Return / throw / raise early for
  invalid preconditions rather than wrapping the whole body in an
  `if`. Max nesting depth: 3 levels. Beyond that, extract a function.
- **Single responsibility.** Each function does one thing. Target
  ≤ 30 lines per function (tooling can't enforce this; apply judgment).
- **No magic numbers or magic strings.** Every literal that has
  semantic meaning gets a named constant. `MAX_RETRY_ATTEMPTS = 3`
  not bare `3`. Exception: `0`, `1`, `-1`, `""`, `true`, `false`
  in obvious arithmetic context.
- **No boolean trap parameters.** `createUser(true)` says nothing.
  Use an options object, named keyword args, or an enum:
  `createUser({ notify: true })`.
- **No commented-out code.** Delete it. Git is the history. If it
  must stay for reference, add a comment explaining why it's
  preserved — not just the dead code itself.
- **Avoid duplication.** Before pasting or rewriting a block that
  resembles existing code, grep the codebase for the operation and
  reuse or extract. Three near-duplicates in the diff (or across the
  repo) is the threshold for extracting a helper — once duplication
  ships, every consumer accretes tests against its copy and
  consolidation cost climbs.
  - Two duplicates can stay; copy-paste the third time means lift.
  - Pure-coincidence similarity (same shape, unrelated semantics)
    is not duplication — do not force an abstraction across it.
  - A value one side already owns as a constant (another
    language, service, or config) → fix it on the owning side or
    read it from there; never mirror it in a second language. (A
    mirrored constant drifts with no test to catch it.)
- **Invoke `wk-refactor` when duplication is frequent.** If the
  current change touches ≥ 3 near-identical sites, or the codebase
  already carries ≥ 5 copies of a pattern the change extends,
  invoke `wk-refactor` to lift-and-migrate **before** extending the
  pattern further. Match the lift → migrate → extend ordering from
  `wk-workflow`'s prefactor probe; new behavior rides on top of the
  helper, not alongside another copy.

## Apply or Report

- **Auto-fixable** (mechanical) → apply silently, note in the commit message.
- **Requires judgment** → surface as a suggestion before committing: what the
  finding is, where, and a concrete fix sketch.
- **Conflicts with project config** → suppress; never fight the linter.

## Post-Completion

Invoke `wk-learn workstyle-structure`.
