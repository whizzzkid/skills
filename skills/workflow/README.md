# wk-workflow

> Master workflow for all development tasks — orchestrates every wk-* skill in prescribed order.

**Version:** `2027.01.01-000335`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | not directly invocable |
| Model-invocable | automatic: fires on every task that will produce code changes, a commit, or a PR |

## How It Works

```mermaid
flowchart TD
    A[Phase 1: wk-plan] --> B[Phase 2: Implement]
    B --> B1[Each step: tests → wk-workstyle → wk-docs → capture audit → wk-commit]
    B1 --> C[Phase 3: Test — happy + sad + edge]
    C --> C1[Phase 3.5: refactor/reuse scan]
    C1 --> C2[Phase 3.6: frontend live preview when UI changes]
    C2 --> G[Phase 5: wk-pr — draft first, then mark ready]
    G --> D[Phase 5.5: wk-adversarial-review]
    G -.->|CI runs concurrently| H
    D --> E{Verdict}
    E -->|blocked| F[Fix blockers via wk-commit → re-invoke]
    F --> D
    E -->|clear| H[Phase 6: CI Fix Loop — max 3 attempts]
    H --> I{CI green?}
    I -->|no — 3 attempts| J[Stop + ask user]
    I -->|yes| K[Phase 6.5: resolve review comments]
    K --> L[Phase 7: wk-docs final audit]
    L --> M[Phase 8: wk-retro — NON-NEGOTIABLE]
    click A href "https://github.com/whizzzkid/skills/blob/main/skills/plan/README.md" _blank
    click D href "https://github.com/whizzzkid/skills/blob/main/skills/adversarial-review/README.md" _blank
    click G href "https://github.com/whizzzkid/skills/blob/main/skills/pr/README.md" _blank
    click K href "https://github.com/whizzzkid/skills/blob/main/skills/pr-resolve/README.md" _blank
    click L href "https://github.com/whizzzkid/skills/blob/main/skills/docs/README.md" _blank
    click M href "https://github.com/whizzzkid/skills/blob/main/skills/retro/README.md" _blank
```

## Noteworthy

- **Resolve authorized corrections directly.** Fix stale inherited PR text and report changes to review inputs;
  ask before changing the design or expanding scope.

See [failure modes by phase](references/failure-modes.md) for the reasoning behind the checks.

- **Long checks stay visible.** Wait for required approval, then announce and run each check expected to exceed
  a minute in its own background task with a readable log and progress updates.

- **Scope clarifications by actor.** Recheck what remains authorized; a service's runtime restrictions do not
  determine whether the user authorized publication.

- **Check growth before each push.** Compare cumulative hand-written churn with the plan; pause at roughly
  triple the estimate. Report net code, test and documentation lines separately in PR updates.

- **One pin, one reader, one assert** — a tool version lives in a single pin file that every installer reads, and the
  install asserts the installed version matches it.
- **A ticket key routes through [`wk-jira`](../jira/README.md) before planning** — Phase 1 invokes the claim first and re-checks live ticket
  status at each PR state change, since the claim rule otherwise lives in a skill that never loads.
- **Repo convention is probed before the first branch** — the Phase 2 pre-flight reads branch protection, `CODEOWNERS`,
  and first-parent history; a direct-to-default repo gets commits on default and no PR.
- **The branch pre-flight checks content, not just the name** — before the first edit it lists the commits between the
  base and `HEAD`; a commit the task did not produce means the branch is stacked on unmerged work, so the agent asks
  whether to stack or rebase before editing.
- **Upstream OSS etiquette** — contributing to a public project the user does not own starts by reading its
  contributor guides and searching its issues/PRs; the project's rules win, the PR stays low-noise, docs and website
  ship with the change, and an upstream issue is reused or filed (after local validation) and linked.
- **Coupled edits land all-or-nothing** — when one edit is useless or harmful without another, Phase 2 names the
  coupling, checks every anchor and target before applying either, fails loudly on a missing one, and adds a sad-path
  test per missing precondition.
- **Schema dumps:** replay migrations in a fresh test database after other writers, then check the staged
  dump for unrelated changes.
- **Private retries:** verify the target and replay by reference without copying message bodies.
- **Partial writes:** test a mid-loop failure and verify that reporting covers every committed row.
- **A race goes red before it is fixed** — a race/ordering bug is reproduced against the unfixed code first; a green
  reproduction refutes the premise, and the user is asked before any edit.
- **A claimed gap cites the file** — before saying an artifact (including one the agent wrote) lacks something, the
  agent greps it that turn and quotes the line, or labels the claim unverified.
- **A choice question is proposed, not asked, when an input answers it** — before offering options, the agent re-reads
  each linked doc for that decision's rule and checks the data it names, then proposes the derived answer.
- **Lifecycle-dependent UI goes live early** — a change that leans on framework lifecycle is driven in a real browser
  right after its first wiring commit, and each browser-observed lifecycle step becomes a fake-harness regression test.
- **Every shared screenshot matches HEAD** — any commit that changes rendered output re-runs one capture script for
  every capture shared in the PR, docs, or a hand-off and deletes superseded files before the fix is claimed, so no
  shared capture predates the last visual commit.
- **No commit while a parallel agent may hold a mutant** — agents share the working tree, so before committing with
  agents possibly live, confirm they finished and diff every production file against the intended change.
- **One command per Bash call** — no `&&`/`||`/`;` chains; independent commands run as parallel calls so each stays
  reviewable and classifiable. A pre-send check splits any chain first (stage, commit, push = three calls).
- **A "slow" build is diagnosed before it is optimized** — long-lived compiler processes at ~0% CPU are blocked, not
  working; Phase 3 samples one, checks inherited header/SDK env against the pinned toolchain, and reproduces on a
  minimal input before any flag change.
- **Plan diff at every batch boundary** — done vs remaining is checked after each batch, the next covered item starts
  without asking, and anything not done is deferred explicitly with a reason, never silently dropped; a gap that
  defeats the ticket's stated outcome is in scope and never self-deferred.
- **Live learning capture is a Mandatory Activation rule** — invoke
  [`wk-learn`](../learn/README.md) immediately on a correction, scope redirect, user-supplied fix (even one not
  phrased as a correction), self-caught error (a verifier refuting a claim or a negative control that stays green counts, even mid fix loop), or
  tool/environment/API failure that needed a workaround (a refused or 4xx call that changed the next command counts,
  even when a skill documents the fallback), before continuing; also invoke it after every skill run.
  Phase 2 checks capture before retries and audits qualifying failures before each commit.
  A size challenge or repair of your own output
  (corrected PR body, replaced watcher, fallback after an API error) is a trigger.
  Phase 8 only audits that capture.
- **No opt-out, no size exemption** — "this is small" and "just a quick fix" are explicitly
  named red flags. If a diff will be produced, the full workflow applies.
- **Format skills run before their first matching edit:** Phase 2 enumerates
  planned file types and invokes [`wk-markdown`](../markdown/README.md),
  [`wk-mermaid`](../mermaid/README.md), or another applicable format owner before
  patching that content; arch-bearing paths run the
  [`wk-arch-review`](../arch-review/README.md) detector and retain its
  draft-complete authoring gate.
- **Skill invocation is mandatory** via the `Skill` tool — approximating skill behavior with
  raw commands skips guards and conventions that the skills contain.
- **Outbound writes load their owner in the same turn** — every comment, reply, reaction, or message invokes
  [`wk-gh`](../gh/README.md), [`wk-jira`](../jira/README.md), or [`wk-slack`](../slack/README.md) plus
  [`wk-tone`](../tone/README.md), even mid-step inside another skill.
- **Re-check command-level triggers before a CLI's first use.** Task-level
  selection is not enough when a later command activates a subsystem skill.
- **Mandatory PR lifecycle authorizes first publication.** Push the tracked task
  branch and create its PR; ask only where the governing workflow leaves
  publishing optional.
- **Progressive disclosure:** the skill is debloated under 500 lines. Phase 1 delegates to
  [`wk-plan`](../plan/README.md), and later phases invoke focused skills instead of inlining their full
  rule sets.
- **Phase 1 delegates to [`wk-plan`](../plan/README.md)** — all planning gates and probes live there:
  Jira pre-flight, user-provided artifact first, prefactor probe, intra-file duplication probe,
  spec pre-flight, new-capability probe, rule-set doc sync probe, tool-swap flag-parity probe,
  and producer-audit probe. A plan the user supplies — or one produced earlier this session —
  is never re-planned: it is validated for stale references, then executed from Phase 2.
- **Optional cross-repository scope is explicit:** confirm before inspecting or changing a sibling repository, and
  prefer its runnable devcontainer before proposing task-specific host installs.
- **Each phase PR ships only its phase's deliverable:** scaffolding, fields, or config that only a later phase of a
  multi-phase spec uses waits for that phase.
- **Every addition is weighed against the user's goal:** a new prompt, flag, or config key needs a reader in the same
  change; native tool commands beat a diverging wrapper; a workaround forced by the user's process choice is named
  ("X by hand; X is simpler") before it is automated; headless runs keep stored machine facts; tests that run a tool's
  `init`/`apply` run in a container.
- **A new step inherits only the guards that ran before it:** any bound or format assumption on an input cites a
  validation already run at that call site, else it gets a local guard and a malformed-input sad-path test.
- **The current dedicated task branch is authoritative:** do not propose
  another branch unless the checkout is default, detached, carries unrelated
  dirty work, or the user asks for additional isolation.
- **Artifact sync with code changes** — a commit changing logical structure must update spec,
  plan, inline comments, test names, and any ADR in the same commit (mechanics in
  [`references/doc-sync-mechanics.md`](references/doc-sync-mechanics.md)). No deferred rewrites.
- **One review gate, anchored to merge — Phase 5.5 is its only dispatch point.**
  [`wk-adversarial-review`](../adversarial-review/README.md) runs after publish
  and ready, so CI runs concurrently. Clearance follows reviewed work:
  finding-response commits and tree-identical rewrites preserve it; unmatched
  scope, refactor, or logic gets one delta-scoped review.
- **PR created is not done:** the CI watch starts in the same turn as the PR create or push, and nothing is reported
  complete before CI is green or a failure is diagnosed.
- **Waits use the completion notification, not a process match:** a `pgrep -f` / `ps | grep` loop matches its own
  shell or a sibling waiter and never exits; a forced probe brackets one pattern character.
- **CI fix loop** has a 3-attempt limit with an axis-of-variation check: attempts 1 and 2 on
  the same axis require broadening to a different axis on attempt 3, not "the same thing harder."
- **Post-push verification adds evidence:** poll CI for the pushed SHA; do not
  repeat a local gate that already passed for that exact commit.
- **"Every path" invariants get a termination matrix first:** every exit code, exception, signal, failed external
  update, and crash before/after the success write is listed and tested before the first push.
- **Isolate scratch controls:** verify each gate’s checkout, runner status and expected test count.
- **Dependent verification fails fast:** run expected-red proofs separately
  from later green gates, or start a grouped shell command with
  `set -euo pipefail`.
- **Execution environment is selected before validation:** inspect tracked container and runner configuration, use a
  runnable documented project container, and surface its absence before falling back to the host.
- **Environment failures block only their gates:** a credential, registry, or install failure stops the gates that
  need it, not implementation — work is still written and committed, and the blocker is reported against the
  unverified gates.
- **Mixed-toolchain boundaries are explicit:** name the subsystem owning a secondary-toolchain command before its
  first invocation, then still run the repository-wide primary gate.
- **Recursive repository searches are bounded before execution:** prefer tracked-content search; otherwise exclude
  dependency, distribution, coverage, cache, and generated-output directories.
- **Published statistics get a meaning check:** before a data artifact ships, each number's population and
  denominator is stated, checked against domain priors (monotonic cumulative shares, shares summing to ~100%, no
  cutoff-made zeros), defined once across every view, and recomputed independently.
- **User-loadable artifacts are built last:** enumerate required gates that write the handoff directory, run those
  gates first, then build and validate the deliverable as the final artifact-producing command.
- **Platform-pinned visual baselines come from CI:** inspect actual, expected, and diff images, then replace only the
  snapshots whose artifact confirms the intended visible change.
- **Default-branch-only producer acceptance:** reproduce the pinned producer in an isolated repository or controlled
  live canary before merge, feed exact artifacts and mutable metadata through every downstream required check, and
  keep completion blocked until the first live output passes its own required CI.
- **Phase 8 ([`wk-retro`](../retro/README.md)) is non-negotiable** — mandatory regardless of task outcome, even if
  the session was short or nothing interesting happened.
