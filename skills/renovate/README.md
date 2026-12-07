# wk-renovate

> **Version:** 2026.12.07-231121 · **Group:** pull-request · **Model:** sonnet

Land every open Dependabot PR in the current repo ("gh-deps"): a lone PR is
approved and merged once CI is green; several are batched into a single
combined dependency-update PR — one branch, one review, one merge.

## Why

Dependabot opens one PR per dependency bump. In active repos this creates a
queue of 10–30 open PRs, each needing CI, review, and merge.
[wk-renovate](../renovate/README.md) collapses them into one PR that upgrades
everything at once.

## Trigger

| How | When |
|-----|------|
| `/wk-renovate`, "gh-deps" | One open Dependabot PR → approve + merge; several → combine into one update PR |
| `/wk-renovate cleanup` | Close superseded Dependabot PRs after the combined PR merges |

## Flow

```mermaid
flowchart TD
    A[Discover open Dependabot PRs] --> B{Any found?}
    B -- No --> Z[Report: nothing to do]
    B -- Exactly one --> S1[Check CI green + major audit]
    S1 --> S2[Approve, merge via wk-pr-merge]
    B -- Two or more --> B2[Pause for user confirmation / exclusions]
    B2 --> C[Create combined branch from main]
    C --> D[Cherry-pick each Dependabot commit for its manifest change]
    D --> F[Re-resolve lockfile scoped to named packages, pinned to advertised versions]
    F --> V[Regenerate vendored copies a bump invalidates]
    V --> G[Build + tests must pass]
    G --> G2[Audit every major-version change, up or down]
    G2 --> H{Major change or code changes beyond deps?}
    H -- Yes --> I["Invoke [wk-adversarial-review](../adversarial-review/README.md) before push"]
    H -- No --> J[Skip adversarial review]
    I --> K[Open draft PR, one Closes #N line per original]
    J --> K
    K --> K2[CI green → mark ready]
    K2 --> L[Post-merge: gh pr close stragglers]
```

## Key Rules

- **Single PR fast path** — exactly one open Dependabot PR is approved and
  merged via [wk-pr-merge](../pr-merge/README.md) once CI is green; never
  approve red, never push onto Dependabot's branch.
- **Build, tests, and CI gate the combined PR** — red locally blocks the push;
  the PR opens as a draft and is marked ready only when CI is green.
- **`Closes #N` auto-closes PRs too** — one keyword per PR, one per line
  (`Closes #NNN, #MMM` closes only the first); Step 7 handles any stragglers.
- **Every major-version change is audited** — up or down, direct or
  transitive, found by diffing the lockfile against base; the audit covers
  default-behavior changes, and a reverted safety default is restored
  explicitly with a failing-first spec. A changed default is traced to every
  construction site across the workspace, and network-client defaults are
  timed against an unreachable and an invalid endpoint. A green suite is not
  evidence of safety.
- **Mass count failures are checked for seeded rows first** — the test DB is
  rebuilt schema-only (`db:drop db:create db:schema:load` or `db:test:prepare`),
  never with `db:prepare` or `db:reset`, which seed a DB they create.
- **Derived artifacts regenerate against fresh isolated state** — a throwaway,
  freshly migrated DB, scoped to the bumped packages; never the shared dev DB.
- **Adversarial review** runs when any major change exists or the diff touches
  application code beyond manifests and lockfiles — before the push, never
  after ready, because a user can auto-merge the draft on green CI.
- **Vendored copies regenerate with the bump** — the original PR's failing CI
  log names the regeneration; a vendored file its package's validator compares
  to the installed version is regenerated and committed with the bump.
- **Automated external review** is always skipped for dependency-only updates.
- **Only advertised bumps land** — Dependabot's lockfile is never taken
  wholesale (clean pick or conflict); it is re-resolved scoped to the named
  packages and pinned to their advertised versions, and any unadvertised
  transitive bump is reported and left for a later run. Unsuffixed bundler
  native-gem platform entries Dependabot adds are dropped.
- **Container env is not inherited** — a lockfile regen inside a container
  reproduces the provisioning script's registry-credential export in the same
  exec shell; a deterministic red is rerun with forwarded config-override vars
  unset before any bump takes the blame.
- **Missing private-source credentials fall back to a hand-pin** — a scoped
  re-resolve fetches every source's index, so an absent credential blocks even
  public bumps. The hand-pin runs only after wk-cloudsmith's refresh-then-forward
  sequence fails (a missing API-key env var does not count); each bump is then pinned from Dependabot's lockfile block when
  base already satisfies its constraints, and local gates are reported
  unverified with CI as the gate.
- **Per-bump commits run hooks** — lockfile-only commits are never
  hook-exempt (no `--no-verify` or env disable); a hook that fails because the
  bundle cannot install without an unobtainable credential stops the run for
  the user's call.

## Integration

- Invokes [wk-gh](../gh/README.md) for org-scoped GitHub operations.
- Invokes [wk-adversarial-review](../adversarial-review/README.md) when a major
  change or code change is detected.
- Invokes [wk-commit](../commit/README.md) for the combined and per-bump commits.
- Invokes [wk-pr](../pr/README.md) for PR creation.
- Invokes [wk-pr-merge](../pr-merge/README.md) for the single-PR merge.
