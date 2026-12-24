# wk-gh

> Ensures all `gh` CLI and GitHub interactions are scoped to the user's organization via `$GITHUB_ORG`.

**Version:** `2026.12.24-232552`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | Not user-invocable |
| Model-invocable | automatic on: any `gh` CLI command, GitHub PR/issue/notification interaction |

## How It Works

```mermaid
flowchart TD
    A[Agent about to run gh command] --> A0{"Stored/keyring auth explicitly confirmed?"}
    A0 -- Yes --> A1["Unset GH_TOKEN + GITHUB_TOKEN on every gh command<br/>skip auth inspection"]
    A0 -- No --> B{$GITHUB_ORG set?}
    A1 --> B
    B -- No --> C[STOP — prompt user to export GITHUB_ORG=org-name]
    B -- Yes --> D{User named a different org?}
    D -- Yes --> E[Use that org instead]
    D -- No --> F{User said all orgs?}
    F -- Yes --> G[Skip org filter]
    F -- No --> H[Apply --owner=$GITHUB_ORG to search commands]
    H --> I[Filter notifications to org via jq select]
    I --> J{Current repo in $GITHUB_ORG?}
    J -- No --> K[Warn: current repo is not in GITHUB_ORG]
    J -- Yes --> L[Proceed]
    K --> L
    L --> M[Run gh]
    E --> M
    G --> M
    M --> N{"Authorization failure?"}
    N -- No --> O[Done]
    N -- Yes --> P{"Stored auth explicitly confirmed?"}
    P -- Yes --> Q["Report failure<br/>do not inspect auth or tokens"]
    P -- No --> R["Compare normal vs token-unset gh auth status"]
    R --> S{"Stored credential succeeds?"}
    S -- Yes --> T["Retry affected command<br/>with env tokens unset"]
    S -- No --> U["Diagnose without refreshing credentials"]
```

## Noteworthy

- **Partial stack merge:** compare the old and new child patch series before rebasing again. If equivalent,
  skip publishing and only align a clean, unoccupied local branch guarded by its original tip.

- **Pending-review check before replying** — a GraphQL thread reply joins the acting user's PENDING review and stays
  invisible and a REST reply fails 422, so the check runs before any reply and a thread is resolved only once its reply is visible.
- **Loaded per write, not per parent skill:** a comment, reply, or reaction posted mid-step in another skill still
  invokes this skill (and [`wk-tone`](../tone/README.md)) in that turn; a host-injected PR-description attribution line is never the
  footer — the canonical footer replaces it, so a body carries one attribution line.
- **Outbound comment bodies are terse:** every review body, inline comment, and reply posted for the user leads with
  the point and stops — no process notes, filler praise, or pointers to what GitHub already shows. Calling skills may
  be stricter, never looser.
- **Review queues are unions:** `--review-requested=@me` can omit team-requested PRs and `gh search` returns 30 by
  default, so a queue raises `--limit` above `total_count`, adds `team-review-requested:` per user team, admits a
  `review_requested` notification only after a live PR read, and is reported as "at least N".
- **Hard stop on missing var:** The skill never guesses the org from the current repo URL — if `$GITHUB_ORG` is
  unset, all `gh` operations halt and the user is prompted to set it explicitly.
- **Exceptions are explicit:** The org filter is bypassed only when the user names a different org, says "all orgs",
  or the command targets the current repo directly (e.g., `gh pr view`).
- **Explicit repository selection needs a PR selector:** use `gh pr view <number-or-url> --repo <owner/repo> --web`;
  omit `--repo` when relying on current-branch inference.
- **Artifact download path:** Files saved from `gh` commands go to
  `/tmp/agent/gh/<owner>/<repo>/<resource_type>/<resource_id>/<filename>` — mirrors the Buildkite convention.
- **Notification filtering uses `jq`:** Org-scoping for `gh api notifications` is applied via
  `.repository.owner.login == "$GITHUB_ORG"` in a jq filter, not a CLI flag.
- **Variable-dependent projections use standalone `jq`:** `gh --jq` accepts one expression, so bind shell values by
  piping raw `--json` output to `jq --arg` or `jq --argjson`.
- **Query-bearing REST paths are quoted whole:** shell metacharacters such as `?`, `&`, and `*` must reach `gh api`
  literally instead of being expanded by zsh.
- **Environment tokens shadow stored credentials:** After explicit stored/keyring confirmation, every `gh` command
  removes `GH_TOKEN` and `GITHUB_TOKEN` at the command boundary and skips auth inspection. Without confirmation, an
  unexpected authorization failure is diagnosed by comparing normal and token-unset status before any refresh.
- **Pending-review comments use a follow-up read:** create responses project only review identity/state/commit; the
  review-specific comments endpoint proves staged anchors before any retry decision.
- **A pending review blocks thread replies:** REST `/replies` returns 422 `one pending review`; the skill never submits or deletes the user's draft — it stops and asks the user to submit, discard, or approve adding the replies, then replies in every thread (never a bare reaction or an off-thread issue comment).
- **Pending-review creation rechecks concurrent state:** Re-query immediately
  before create; a newly appeared draft or HTTP 422 triggers content-preserving,
  deduplicated recovery instead of a blind retry. A 5xx, timeout, or unparseable create response gets the same
  re-query first — the review may already exist.
- **Point-in-time footer link:** The canonical outbound footer's
  [wk-skills](https://github.com/whizzzkid/skills) link pins to `tree/main@%7B<UTC>%7D` — a render-time UTC
  timestamp — so readers see the skills as they were when the message posted, not moving HEAD.
- **PR-body footer placement is server-verified:** after create/edit, re-fetch the returned body and rerun the footer
  gate; generated reference metadata is preserved before the final footer, with one bounded corrective resubmission.
- **Body read-modify-write is gated on the read:** a read run outside the repo fails yet leaves an empty capture, so
  the PATCH runs only after the read exits 0, the capture is non-empty, and every replaced substring is present. A
  blanked body is restored from GraphQL `userContentEdits`.
- **Cross-links wait for the create:** a comment naming a new PR/issue number or id is sent in a later call than the
  create that returns it, never in the same parallel batch, so the number is read from stdout rather than guessed.
- **Rollup union rules sit in their own section:** `Reading statusCheckRollup` is placed ahead of the `--watch`
  guidance and applies to every consumer — the watch subcommand, a hand-rolled `until` poll, or a one-shot readiness
  check. CheckRun nodes carry `.status`/`.conclusion`; commit Status nodes carry `.state` with `.status == null`, so a
  filter over one field alone reports green while a pending status context is still building.
- **Rollup granularity:** `statusCheckRollup` has one entry per registered check, not per pipeline job — it answers
  "is the pipeline green", never "did that specific job pass"; a per-job claim must cite the CI provider's per-job
  view and exit status.
- **A watch exit is not the verdict:** `gh pr checks --watch` exit 0 is not green, and a non-zero
  `gh run watch --exit-status` is not red — `gh` exits 1 for command errors too. Every watch exit is followed by a
  terminal-state query (`gh run view --json status,conclusion` or the rollup) on the run resolved from the pushed SHA.
- **A hand-rolled poll proves each poll parsed:** capture `gh` alone and exit non-zero on its failure or empty
  output; the keep-waiting `case` arm lists expected non-terminal values only, and `*)` exits non-zero, so a jq error
  never reads as "still running".
- **Superseded same-head runs:** A cancelled GitHub Actions check waits when a newer run of the same workflow and
  HEAD is live; the newest matching run's terminal conclusion owns the gate.
- **Run event is part of the gate:** Verify the trigger and run for the current ref. A successful
  `workflow_dispatch` run proves commit execution only; PR readiness still requires the live rollup and merge state.
  PRs created or updated with the repository `GITHUB_TOKEN` can have PR-context runs awaiting explicit approval;
  unattended creation uses a GitHub App installation token or personal access token.
- **Green visible checks can still omit a required context:** when merge state is
  blocked, compare ruleset requirements against the current HEAD rollup; an
  absent context is a blocker without a failure.
- **Platform-behavior claims cite a reference or a probe:** before saying what a keyword, event, or API does, the
  agent quotes the matching skill reference; with no reference and no cheap probe, it labels the claim unverified and
  gives the post-event check. A field that does not cover the case (`closingIssuesReferences` for a PR target) is not
  evidence.
- **A force-push never purges history:** before promising old commits are gone, the agent probes for PR refs
  (`refs/pull/*`, read-only on GitHub) and forks; any hit keeps old commits fetchable by SHA, so it offers only a fresh
  single-commit repo or a GitHub Support purge, rotating any leaked secret first.
- **"Can't block merge" is a cited claim:** before calling a check or red build advisory, read the branch's
  ruleset rules and classic protection and cite the required contexts; pipeline config never proves it.
- **Before stack replay:** verify the fork and ordered open-layer commits; abort on drift.
- **Stack metadata is not a gate SHA:** use `gh stack view --json` for topology
  and membership, then resolve each pull request's live `headRefOid` with
  `gh pr view` before CI or merge gating.
- **Stack membership comes from GitHub:** a remotely created stack is invisible to local stack state, so the agent
  imports it with `gh stack checkout <pr-url>` first; native members' bases are locked, so a refused `--base` retarget
  routes to `gh stack` commands, never a retry.
- **Retries test `gh` itself, not a filter:** a retry loop captures `gh` output alone, retries until both the exit
  code and a non-empty result succeed (backing off at least 15s), and filters afterwards — a piped `grep -v` succeeds
  on error text and ends the loop on a failure.
- **Model-invocable only:** This skill is a guard rail, not a user command — it fires silently alongside any other
  skill that uses `gh`.
