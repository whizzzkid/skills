# wk-renovate

> **Version:** 2026.12.31-232021 · **Group:** pull-request · **Model:** sonnet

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
    A[Show bumps and flag majors] --> B{Eligible after exclusions?}
    B -- No --> Z[Report no eligible updates]
    B -- Exactly one --> S1[Check CI green + major audit]
    S1 --> S2[Approve, merge via wk-pr-merge]
    B -- Two or more --> T{Sole owner and no overlapping PR?}
    T -- No --> U[Coordinate with peers before proceeding]
    T -- Yes --> C[Create combined branch from the target base]
    C --> D[Cherry-pick each Dependabot commit for its manifest change]
    D --> F[Pin advertised versions and verify lockfile scope]
    F --> P[Rerun failing source checks on scoped updates]
    P --> V[Regenerate vendored copies a bump invalidates]
    V --> G[Build + tests must pass]
    G --> G2[Audit every major-version change, up or down]
    G2 --> H{Major change or code changes beyond deps?}
    H -- Yes --> I["Invoke [wk-adversarial-review](../adversarial-review/README.md) before push"]
    H -- No --> J[Skip adversarial review]
    I --> K[Open draft PR, one Closes #N line per original]
    J --> K
    K --> B1{"Review bot skips drafts?"}
    B1 -- Yes --> R["Self-review then mark ready immediately"]
    B1 -- No --> W["Wait for green CI unless directed otherwise"]
    W --> K2["Require green CI before merge"]
    R --> K2
    K2 --> L[Post-merge: gh pr close stragglers]
```

## Key Rules

- **One batch owner** — check peer sessions and open PRs for shared updates before branching.
  Coordinate overlaps and recheck before publishing.

- **Discovery** — flag majors and honor explicit exclusions before edits.
  Proceed without a confirmation pause; excluded PRs stay open.
- **Single PR fast path** — exactly one eligible Dependabot PR is approved and
  merged via [wk-pr-merge](../pr-merge/README.md) once CI is green; never
  approve red, never push onto Dependabot's branch.
- **Build, tests, and CI gate the combined PR** — red locally blocks the push;
  open a draft and mark ready after self-review if the review bot skips drafts.
  Otherwise wait for green CI unless directed to mark ready early. Merge still requires green CI.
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
- **Recheck source failures** — rerun each failing check on the scoped updates before changing code or
  generated files. Regenerate and verify vendored copies when their validator confirms a mismatch.
- Skip optional external reviews for dependency-only updates; repository review requirements still apply.
- **Only advertised bumps and required companions land.** For Bundler, copy
  complete spec blocks and matching checksums for the target platforms.
  Require a byte-identical lock after plain `bundle lock` at each stage.
  Report omitted transitive bumps, highlighting security fixes.
- **Container env is not inherited** — a lockfile regen inside a container
  reproduces the provisioning script's registry-credential export in the same
  exec shell; a deterministic red is rerun with forwarded config-override vars
  unset before any bump takes the blame.
- **Unavailable credentials** — only after [wk-cloudsmith](../wk-cloudsmith/README.md)
  refresh and forwarding fail, allow unvalidated pins needing no companion
  changes. Report local gates unverified and require green CI.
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
