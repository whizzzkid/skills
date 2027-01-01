# wk-adversarial-review

> Adversarial review of the current branch before it merges — **exactly one run per change**, at the completion gate (plan executed, PR published and ready). Every other skill reads the recorded verdict instead of dispatching.

**Version:** `2027.01.01-001836`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-adversarial-review [base-branch]` |
| Model-invocable | completion gate only; readers never dispatch |

## How It Works

```mermaid
flowchart TD
    A[Resolve base branch] --> B[Build diff surface map]
    B --> C[Run 103 mechanical sweeps]
    C --> D[Spawn fresh adversarial subagent]
    D --> E[Playground validation]
    E --> F{Verdict}
    F -->|Clear| G[Write .cleared-SHA.json<br/>Hand back to caller]
    F -->|Blockers| H[Print blocker list<br/>Refuse to proceed]
    F -->|Suggestions only| I[AskUser: fix/clear/defer]
    H --> J[Caller fixes → re-invoke]
    J --> K{Only recorded finding responses?}
    K -->|yes| V[Validate recorded fixes only]
    V --> F
    K -->|new work| C
    I --> G
```

## Noteworthy

- **Second opinion:** A tool failure before review blocks clearance. Each verdict record and the hand-off
  report `not run` with the error.

- **Shallow history** — use a complete host comparison and its merge-base files throughout the review.
  Stop if the range or coverage cannot be verified.
- **Necessity first** — the reviewer estimates the smallest design from the request and diff before seeing the
  PR rationale. Group related findings by cause without dropping evidence or skipping the full review.

- **Trace approval paths** — compare issuer and consumer rules and verify the approval records the required review,
  not an automatic pass or an earlier status check.
- **One skeptic per blocker** — each blocker gets a fresh skeptic that tries to refute it with a reproduction; a
  refuted blocker becomes a `question`.
- **Perf findings are sequenced before they become tickets** — a request-count or latency finding needs the
  before/after request sequence (completed vs aborted) or a measurement; otherwise it is a `question`, not a follow-up.
- **No opt-out exists.** "Small fix", "trivial", and "docs-only" are explicitly named red flags, not exemptions — even a docs commit can contradict test counts in a spec.
- **New third-party access to credentials blocks clearance.** Require isolation or removal of the access path,
  a controlled CI probe, and regression tests for manual security checks, including download integrity.
- **Artifact over authority.** Containers executing branch-controlled code receive
  only host-fetched least-privilege artifacts; do not forward an authentication
  agent or broad credential merely to fetch one.
- **Clearance follows reviewed work, not SHA equality** — tree-identical rewrites
  preserve the record. Finding-response commits get targeted validation; only
  unmatched scope, refactor, or logic triggers a delta-scoped review. A smaller replacement design is new work.
- **Review changed contracts.** Check for hidden required keywords, stale output when posting stops, and repeated
  message text. Weigh the cost of suggestions against the risk they address.
- **103 mechanical sweeps run unconditionally** before LLM reasoning.
  Lower-frequency shape-specific sweeps live in
  `references/sweep-catalog-extended.md` under the same rule. The catalog covers
  security, sibling parity, guard correctness, docs/spec sync, contract
  widening, pipeline forwarding, cross-language stamped-binary contracts,
  LLM field preservation, log parsing, gate exit-status contracts,
  runtime portability, CI-first build-label derivation, canonical numeric-text
  parsing, semantic public-projection probes, and test quality —
  including stable identities shared across typed sources and static fixtures,
  deterministic browser-profile parity across sibling harnesses, and bounded
  port-handoff recovery. Task-registry migrations sweep workflows, setup/help
  text, and source comments until only the registry definition retains the raw command. Signature changes also trigger
  whole-repo stub and harness sweeps, with one real consumer driven per distinct harness.
- **One dispatch per change** — the completion gate owns the run;
  [`wk-pr-resolve`](../pr-resolve/README.md),
  [`wk-pr-review`](../pr-review/README.md),
  [`wk-pr-takeover`](../pr-takeover/README.md), and readers consume records.
  Fix rounds validate recorded findings without re-running sweeps or a subagent.
- **A stack is reviewed once** — with unreviewed lower layers, the top layer's run diffs the whole stack against the
  default branch, attributes each finding to the lowest layer that adds the line, and records a verdict for every
  covered layer head; fixes land on that layer and propagate upward per [`wk-pr`](../pr/README.md)'s stacking rules.
  An unignored `.review-playground/` goes in the local `info/exclude`, never a committed `.gitignore`.
- **[`wk-pr-merge`](../pr-merge/README.md) is record-only** — missing clearance
  or genuinely new work returns to the completion gate; merge never dispatches.
- **Fresh adversarial subagent** — the diff is piped directly, never hand-transcribed; the subagent stays coverage-aware, refactor-aware, relocation-aware, and introduction-claim-aware, auth-boundary-aware (background fetches on public pages are re-checked against a moved auth boundary in a no-session browser), and transaction-state-aware (a change or fix sketch that disconnects, resets, or swaps a connection is traced through every open transaction and savepoint), and fail-safe-policy-aware (a promised safe outcome on dependency failure is checked on its raise path, a repeated call, every later call site in the same unit of work, and any noise filter — not only at its entry point). The brief states only environment facts proven by a command, with a
  fetch command for anything missing, and names every stateful resource shared with other checkouts (DB server,
  containers, caches) as off-limits to destructive commands; schema commands run only on a per-review database.
- **Playground validation is mandatory** for any runtime-behavior claim — findings that cannot be reproduced in
  `.review-playground/` are downgraded from `blocker` to `question`. Every local run is scoped to the changed examples
  (never a suite or whole spec directory) — CI owns full-suite regressions, and mutation cycles inherit that scoping.
  A passing no-op control and each mutant must run the same nonempty set of intended examples.
  Under broad exception handling, confirm the changed path completed before reporting a survivor.
  Rerun a non-crashing equivalent if the handler swallowed an exception.
  Every mutant is restored from a pre-mutation playground copy and `cmp`-checked, never through VCS. Mutants include
  reverting a new call site to its old path, so a green caller suite exposes untested wiring.
  A guard test (golden, snapshot, drift check) that kills a mutant is re-run after obeying its own failure message; a
  green without the guarded step (version bump, migration) is a bypass blocker.
  The playground step owns the runtime matrix, mutation testing, the standalone upstream-source harness, specialized
  producer/consumer / cluster / interface-contract / allowlist checks, and read-based analysis for
  doc/prose/compression diffs (gate-survival-by-substance, count cross-checks, relocation portability). Privilege
  checks trace the generated target artifact and assert unaffected sibling targets omit the grant.
- **Consumed as the investigation engine by [`wk-pr-review`](../pr-review/README.md)** — it delegates Phase 3 here and maps the returned findings into PR comments.
- **Partial writes:** Check every per-item write loop across the diff. If a failed write stops the loop,
  identify what retries the skipped items.
- **Targeted fix validation caps at 3 cycles.** After 3 blocked rounds, surface
  to the user; recurrence means diagnosis or design is wrong.
- **This skill is a gate, not an actor.** It never pushes, never posts PR comments, never edits the PR — those actions belong to the calling skill ([`wk-pr`](../pr/README.md), [`wk-workflow`](../workflow/README.md), [`wk-pr-resolve`](../pr-resolve/README.md)).
