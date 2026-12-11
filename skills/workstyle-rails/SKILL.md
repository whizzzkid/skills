---
name: wk-workstyle-rails
description: >-
  Use when a Rails/Ruby project command (`bundle exec`, `bin/*`, `rake`,
  `rails`) fails to start with a missing gem or uninitialized environment.
  Enforces the canonical bootstrap (`bin/setup`) before any manual gem install
  or env repair — fix the root cause, don't pivot. Project bootstrap scripts
  are authoritative. Also use after editing a routes file in a Tapioca/Sorbet
  app — regenerate the full DSL RBI set, never a constant-scoped subset —
  and when adding a config key meant to be set per environment or from a
  secret — trace the config library's source chain before wiring it.
argument-hint: '[check]'
allowed-tools:
  - Read
  - Glob
  - Bash
model: haiku
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2026.12.11-224526"
  internal: false
  model:
    openai: gpt-5.6-luna
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-2
---

# Workstyle — Rails

Ensures the agent initializes a Rails project through its canonical bootstrap
script before attempting manual environment repair. Part of the
[`wk-workstyle`](../workstyle/README.md) family. **Project bootstrap scripts
are authoritative — run them, do not reinvent them.**

## When to Use

Auto-invoked whenever a Rails/Ruby project command fails with a missing-gem or
uninitialized-environment error. Trigger contexts:

- A `bundle exec …`, `bin/<script>`, `rake`, or `rails` command fails with
  `GemNotFound`, `Could not find … in locally installed gems`, `cannot load
  such file`, or a similar bundler/environment error.
- About to run `gem install` or `bundle install` manually to fix such a failure.
- Setting up or re-initializing a checked-out Rails repo.
- Just edited a routes file in an app that commits Tapioca DSL RBIs.
- Adding a config key meant to be set per environment or from a secret.

Manual: `/wk-workstyle-rails check` — report the repo's bootstrap entry point.

## Core Rule: bootstrap before manual repair

**When a gem or environment command fails, run the project bootstrap before any
manual `gem install` / `bundle install` / config repair.**

Many Rails repos wrap environment initialization in `bin/setup` — often
delegating to a dev-environment tool (`gdev setup`, `mise exec`, Docker). Until
that script runs, `bundle exec` and `bin/*` commands fail. A failed
infrastructure command is a signal the environment is uninitialized, **not** a
reason to abandon the task and pivot to unrelated code changes.

## Step 1: Locate the bootstrap entry point

Check, in order, for the canonical initializer:

```bash
for f in bin/setup bin/bootstrap script/setup Makefile; do
  test -e "$f" && echo "FOUND: $f"
done
```

- `bin/setup` is the Rails convention and the default target.
- A `Makefile` may expose `make setup` / `make bootstrap` — read it to confirm.
- No bootstrap script found → fall through to Step 3.

## Step 2: Run the bootstrap, then retry

- If authorized to run commands, run the bootstrap and re-run the original
  failing command:

  ```bash
  bin/setup && <original failing command>
  ```

- If not authorized, stop and instruct the user to run it themselves (suggest
  the `! <command>` session prefix), then retry.
- Bootstrap scripts can be slow (gem builds, asset compiles, container starts) —
  allow a generous timeout; do not assume a hang.

## Step 3: Only then, manual repair

- Run manual `bundle install` / `gem install` **only** after the bootstrap
  script is absent or has itself failed.
- A bootstrap failure is the real bug — surface its output; never silently
  pivot away from the blocked task to unrelated edits.

## Generated RBIs after a routes edit (Tapioca)

- **After any routes-file edit, run a plain `bin/tapioca dsl` — never a
  constant-scoped subset.** (The URL/path-helper compiler reads the whole
  routing table, so every route change alters its RBIs; a subset run leaves
  them stale and CI's `tapioca dsl --verify` fails.)
- **Never pass `tapioca dsl` a constant that does not resolve.** (It prints
  `Error: Cannot find constant '<Name>'` and deletes that constant's generated
  RBI instead of refreshing it.)
- Before staging, check `git status` for deleted RBI files — any deletion is a
  regression; stage only the RBI paths the run changed (per `wk-commit`).

## Environment- or secret-configurable settings

**HARD RULE — read the config library's resolution chain before wiring a
secret-settable key.** Trace its sources in order (process cache, env vars,
external secrets store, manifest/YAML) from the library's source, not its
docs; "has a manifest entry" never means "settable from a secret". (A key
added only under the manifest's default block was never looked up in the
secrets store — that library consults it only for keys each env block
declares as sensitive — so a stored secret would be silently ignored.)

- Declare the key in **each deployed env block** the way the library
  requires for secret lookup (e.g. a sensitive/nil marker), not only a
  default.
- Keep a dev/test default so local boots and specs need no secret.
- Name the env-var override in the docs or PR.
- State restart semantics from the cache layer: a per-process cache means a
  changed value applies after restart, never "on the next run".
- Note the secret must exist in every deployed env before the first reader
  ships.

## Common Mistakes

- **Pivoting away on a gem error.** A `GemNotFound` from `bundle exec` means the
  environment is uninitialized, not that the command is wrong. Bootstrap first.
- **Reinventing bootstrap by hand.** Manual `bundle install` skips the dev-tool
  delegation (`gdev`, `mise`, Docker) that `bin/setup` performs — leaving the
  environment half-initialized.
- **Treating a slow bootstrap as a hang.** Allow time for gem builds and
  container starts before aborting.
- **Regenerating only touched constants after a route change.** Route-helper
  RBIs depend on the routing table, not on the files you edited.

## Requirements

- Read access to the repo root (`bin/`, `script/`, `Makefile`)
- Bash access to run the bootstrap script (when authorized)

## Post-Completion

Invoke `wk-learn workstyle-rails`.
