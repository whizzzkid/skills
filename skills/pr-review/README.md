# wk-pr-review

> Thorough, adversarial code review of a GitHub PR — delegates deep investigation
> to [`wk-adversarial-review`](../adversarial-review/README.md) and posts a pending
> review for human submission.

**Version:** `2026.12.31-221843`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-pr-review [light\|medium\|heavy] [approve] [PR number or URL] [focus...]` |
| Model-invocable | Automatic on: "review this PR", "review code changes", "create review comments", or "investigate a pull request" |

## Review Modes

| Mode | Scope | Time box |
|------|-------|----------|
| `light` | Diff, description, and PR claims validated; objective static review; no adversarial dispatch | a few minutes |
| `medium` (default) | light + adversarial harness that tries to break the change + thorough arch/functional review | 10–15 min |
| `heavy` | medium + runs the change (browser for UI), every local gate, full path/edge/mutation matrix | confirms first |

`heavy` always asks before starting; non-interactive callers (e.g. sitrep auto-reviews) fall back to `medium`.

## Approve Flag

A preference for smaller PRs directs the review. It does not block approval on its own. Clarify ambiguous wording
before reviewing. Hold approval for unmet conditions or unanswered size or necessity questions. Before line review,
compare hand-written lines with the smallest change that meets the original request. Group three or more symptoms
of one design flaw together.

Add `approve` (e.g. `/wk-pr-review medium approve 123`) to submit the review as an approval on your behalf when every
PR claim is marked Confirmed/Refuted/Unverified, existing comments and bot findings have been processed, and it has
no `concern:` comments, no blocked verdict, no open prior concern, no failing required check, and you are not the
author. Required checks are re-queried live at the gate (never the Phase 1 snapshot); a pending or not-yet-posted
required check is not a failure but is named in the terminal. Any gate miss → the review stays pending and the
terminal lists why. If auto-merge is enabled and the review has any suggestion or question, it disables auto-merge
before approving (and says so in one body sentence) so the approval does not merge the PR before the author reads the
comments; if auto-merge cannot be disabled, the review stays pending. Without `approve`, the review is always pending.
Dispatched callers never approve: a multi-PR `approve` run fans out one pending-only reviewer per PR, hands each the
sibling PRs and shared claims, and keeps every gate and submit in the parent. A submit error is checked against the
PR's review list before it is reported, since the approval can land despite a 422.

## Focus Argument

Anything after the PR (or after the last recognized token) is free-text focus, e.g.
`/wk-pr-review heavy 123 retry logic under partial network failure`. Focus items rank ahead of the author's asks and
get at least one targeted adversarial run in every mode, but the full diff is still reviewed. Each item's outcome is
reported in the terminal, never in the GitHub review body.

## How It Works

```mermaid
flowchart TD
    M{"Mode: light / medium / heavy"} -->|heavy| Q[Confirm cost with user]
    M -->|light / medium| A
    Q -->|yes| A
    Q -->|no| A
    A[Phase 1: Gather context + extract review-focus and PR claims] --> B["Phase 2: Fetch existing review comments<br/>+ own pending draft (re-verify candidates)"]
    B --> C[Resolve stale threads with user consent]
    C --> D[Build exclusion list + bot-findings validation queue]
    D --> E["Phase 3: Read clearance record;<br/>dispatch wk-adversarial-review only if none (not in light)"]
    E --> F[Consume findings; prioritize review-focus; validate bot findings]
    F --> G[Phase 4: Formulate inline comments]
    G --> H[Deduplicate against exclusion list]
    H --> I[Validate comment positions against diff]
    I --> J[Present numbered summary]
    J --> K["Phase 5: Recheck reviewed head"]
    K --> L[POST pending review unless user pauses]
    L --> N{"approve flag + gate passes?"}
    N -->|yes| AM{"auto-merge on +<br/>actionable comments?"}
    AM -->|no| P[Submit pending review as APPROVE]
    AM -->|yes| DA[Disable auto-merge]
    DA -->|disabled| P
    DA -->|denied| O
    N -->|no| O[Open html_url in browser]
    P --> O
```

## Noteworthy

- **Copied components:** compare the implementations and check the original PR for deferred safeguards.
  Where permitted, compare read-only live figures with exact counts for the same population and time window.
  Without comparable evidence, leave the numeric claim unverified.
- **Negative fixtures:** check that the scoring gate rejects a deliberately wrong result for the intended
  reason. A passing score alone cannot show whether the gate reads the fixture's constraints.
- **Merged children:** compare each commit with the final diff and flag stale PR or queued squash text
  before approval. A child merged into the review branch can expand what ships.
- **Unchecked properties:** look for measurements in cited CI artifacts before leaving a gap unverified.
  Compare explanations with the original errors in linked PRs; the same symptom can have different causes.
- **Related changes:** test the combined tree in a scratch location the repo permits. A clean merge proves
  only that Git could combine the changes, not that generated output and consumers still agree.
- **Atomic stacks:** check the top and every layer against the current default branch, then test the integrated
  top. Rehearse migrations with existing rows and confirm the runner actually applied them.
- **Absence claims:** check whether another emitter or handler observes the same event through a different
  input. Distinguish partial coverage from a complete duplicate.
- **Prompt changes:** Authorized comparisons use the same inputs, production model and source access on base
  and head. Each rate lists any gaps. For multi-stage policies, Phase 1 checks which stage can enforce each rule,
  compares rejection rates across checks on the same sample and tests accuracy against labeled outcomes before
  and after the prior merge.
- **The review body is the verdict line plus the footer** — with or without concerns. Inline comments carry the
  substance; a pre-POST gate cuts every extra sentence that is not an un-anchored concern, a `Re:` answer, an
  evidenced bot reply, or the auto-merge-disabled note. Review depth is reported in the terminal, never on GitHub.
- **The posted body is echoed in the terminal** — after every create, recreate, or approve, the exact root comment
  (verdict line plus footer) prints in a fenced markdown block, since GitHub's pending-review UI may drop it at submit.
- **Verifier severity is a draft** — verifier prompts carry the severity definitions verbatim, and every
  verifier-assigned `concern` is re-mapped against them before the approve gate; a blocker that needs non-default
  config becomes a `suggestion`, one that needs unpinned external behavior a `question`.
- **The pending-review POST is its own Bash call** — payload via the Write tool, footer gate and `open` as separate
  calls; a hook input-rewrite denial gets one retry, then a hand-off with the payload path.
  A denied browser `open` falls back to printing the review URL; it is never retried.
- **Lintable nits are never findings:** line width, wrapping, whitespace, import order, and quote style are a linter's
  job, whether or not the repo runs one. A missing lint rule that matters becomes one change-wide suggestion to add it;
  the reviewer's own authoring preferences are never review criteria.
- **Investigation is delegated, and never re-run:** Phase 3 consumes an existing clearance record when one covers
  this HEAD, else dispatches [`wk-adversarial-review`](../adversarial-review/README.md) once; it owns the sweep
  catalog, the fresh adversarial subagent, and all `.review-playground/` validation. pr-review consumes its findings
  and verdict rather than re-deriving them — the verdict never blocks posting, only an `approve` submission.
- **Optional reviewer systems require current-task opt-in:** existing CI-triggered output is consumed as evidence; no
  fresh optional local or external model review starts without an explicit user request.
- **HARD RULE — never submit without explicit user confirmation:** The pending review is created after the
  Phase 4 summary unless the user explicitly pauses; the user still submits it from the GitHub UI. Sole exception:
  the literal `approve` token plus a passing approve gate submits it as `APPROVE` — never `COMMENT` or
  `REQUEST_CHANGES`.
- **Bot findings are validated before reply:** Every active bot comment is routed through the adversarial engine
  and classified Confirmed, Refuted, or Inconclusive. Confirmed findings get silent skip; confirmed-but-narrower,
  confirmed-but-broader, refuted, and agent-backed inconclusive cases get replies with new evidence.
- **`in_reply_to` is invalid in draft review payloads:** The GitHub REST API rejects it with 422. Bot-thread
  replies must either be folded into the review body or posted as live replies — they cannot be embedded in the
  `comments[]` array of the pending review.
- **Author review-focus items must be answered:** Explicit questions or flagged areas in the PR description are
  captured as a `review_focus` list in Phase 1. Every item must be answered inline or in the review body before
  the review is presented — unanswered author asks are a review gap.
- **Architecture changes escalate to [`wk-arch-review`](../arch-review/README.md), once:** Phase 1 runs that
  skill's mechanical detector (design docs, new services/datastores/IaC, trust-boundary or API/contract changes,
  ownership-reshaping migrations), consumes a recorded verdict when one covers this HEAD, and dispatches only
  when none exists — folding its SPOF / unhappy-path / assumption findings in as concerns.
- **The reviewed head is pinned at POST time:** After long probes, Phase 5 refreshes the head and auto-merge
  state before building the review. It still rechecks `headRefOid` immediately before every review
  create/recreate. A mismatch stops the POST and re-derives the review at the new head: findings the delta fixed
  are dropped, changed-hunk probes re-run, every anchor re-resolved, and `commit_id` pins the payload to the new head.
- **Shared files are checked against every consumer:** when the diff edits a file other files include or reference,
  each numbered or named rule reference it makes is resolved inside every includer — the same "rule N" can name a
  different rule per consumer, and the diff alone never shows the mismatch.
- **A reworded message is checked on every branch that shows it:** when the diff rewords or relaxes a headline,
  warning, or severity, each branch that renders the same message or finding (incomplete coverage, muted, collapsed)
  is listed and the claim tested on each — a review that traces only the default path misses the stale copies.
- **A restored doc sentence is caught by its history:** when the diff edits a doc sentence about a guard or
  permission, `git log -S` on the old and new wording shows whether base removed it on purpose; a long-lived branch
  that re-adds it is a regression, and the control it describes is checked against its source.
- **A leftover pending draft is re-verified, not trusted:** a pending review the current user already holds on the PR
  (an interrupted earlier run, or the user's own draft) is read in Phase 2. Agent-authored comments in it become
  candidate findings that are re-checked and re-anchored at the current head; the user's own comments carry over
  verbatim; the new review replaces the draft with the combined set. The summary discloses the replacement, the
  combined payload is saved before the draft is deleted, and a denied delete stops with the draft intact and asks
  the user once.
- **"Fixed" replies are verified, not trusted:** on a re-review each fixed claim gets a mechanical check at the
  head — the finding's pattern is grepped across the file and its siblings, and dependent artifacts are grepped for
  contradictions the fix itself introduced. A partial fix is answered on the original thread inside the pending
  review, and a deferral with no tracking link stays open. When the fix commits rename files, verifiers get an
  old-to-new path map and match each thread by content at its new path, not by its stale path and line.
- **The reviewer's own suggestions are re-reviewed too:** a prior suggestion the author applied verbatim is
  treated as new code — every consumer of the text it changed is checked for fit, and a regression it caused is
  owned in the comment rather than framed as the author's mistake.
- **A gateway error is not a failed post:** a 5xx or timeout on review create triggers a pending-review lookup before
  any retry, since the review may already exist.
- **Size is judged on hand-written lines:** generated files (codegen stubs, lockfiles, snapshots) are counted
  separately, and the size note and any stack recommendation lead with the hand-written line count.
- **Data-heavy diffs:** trace the writer and refresh instructions before classifying data as generated. If unclear,
  ask how the data is refreshed and why it belongs in Git.
- **Requested follow-up tickets:** look up the relevant epic via [`wk-jira`](../jira/README.md) before filing.
  Include the confirmed key in the inline comment only when safe to share.
- **The time box never drops a mandatory dispatch:** over budget, the phase-owned adversarial, arch, and design
  dispatches still run and the overrun is reported in the terminal — disclosing a skip does not make it coverage.
- **Probes without a dedicated container:** a probe may borrow another worktree's running container only for code
  whose dependencies are injected fakes; PR files go to a scratch path (never over that worktree's files), the
  remaining loaded files must match the PR head, the probe's scope is recorded with its result, and copies are
  removed afterward.
- **Governance claims are checked against effective rules:** "only X can change Y" claims are confirmed from the
  branch's effective `pull_request` rule (code-owner review required? how many approvals?), CODEOWNERS errors, and
  recent merges' approvers — bot approvals that fill the required count void an ownership gate. Logic that branches
  on a context field is checked against that field's value in a real production run's inputs.
- **A reimplemented replay cannot refute a claim on its own:** when the repo's tool cannot run and a hash, checksum,
  or count is recomputed by a script, every normalization step the tool applies (split, trim, line endings, excluded
  keys) is read first, and a mismatch stays Unverified until the script matches the tool's logic.
- **Stale-content claims are traced to the copy actually read:** when a PR says a reused image or cache made a run
  use old files, Phase 1 greps which consumer reads the cached copy (a mount or path flag can shadow it) and hashes
  the file in a real run's artifact against both commits before marking the claim Confirmed.
- **Guard claims are attacked through their own failure message:** "cannot drift" or "forces a bump" claims about a
  golden or snapshot guard are replayed by mutating the input and obeying the failure message literally; a green
  without the guarded step refutes the claim.
- **Policy-data changes are judged by effective output:** when a PR edits a rules or policy data file and the repo
  ships its own resolver or evaluator, Phase 1 runs it on base and head over every touched key, with concrete inputs
  expanded from each rule's globs and every actor or modifier dimension. Any output that loosens is checked as a
  claim — a new rule can switch on existing global modifiers that the changed rows never show.
- **Config-key claims are judged by the key's consumer:** when a PR adds or changes a config or frontmatter key and
  says what it does, Phase 1 greps the key's readers and checks which run modes or paths apply it. A mode that ignores
  the key refutes an unqualified claim, an existing test pinning the behavior serves as the proof run, and a mode set
  outside the repo turns the finding into a `question:`.
- **Opaque agent-made identifiers are always flagged:** code-like IDs, batch numbers, or "rule N" references with no
  definition in the repo that reach a human-facing surface get a `suggestion:` asking for a readable name or a legend.
