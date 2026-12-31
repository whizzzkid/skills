# wk-pr-resolve

> Address PR review comments interactively — implement fixes, draft responses,
> and manage the full resolution cycle from branch sync through push, CI
> polling, and session retro.

**Version:** `2026.12.31-231838`

## Invocation

| Mode | Trigger |
|---|---|
| User-invocable | `/wk-pr-resolve [PR number or URL]` |
| Model-invocable | Automatic on PR resolve triggers |

## How It Works

```mermaid
sequenceDiagram
    participant U as User
    participant S as wk-pr-resolve
    participant GH as GitHub API

    S->>GH: Step 1 — identify PR, detect co-author scenario
    S->>S: Step 2 — sync branch via wk-pr-update
    S->>GH: Step 3 — fetch all 3 surfaces (inline, review bodies, issue comments)
    S->>S: Step 4 — generate suggestions with obvious-fix vs judgment-required tags
    S->>U: Step 5 — bulk-queue preview for obvious fixes (queued, NOT applied)
    U->>S: Confirm queue
    loop Per judgment-required comment (one at a time)
        S->>U: Step 5 — present suggestion + options (a/e/d/t/s/r)
        U->>S: Decision
    end
    S->>U: Step 5 — after-decisions summary (obvious + accepted)
    S->>S: Step 6 — apply unified queue, verify, commit (one commit per triage unit)
    S->>U: Step 7 — full summary, ask for confirmation only if decisions were ambiguous
    U->>S: Proceed
    S->>S: read adversarial-review record (no dispatch — gate owns the run)
    S->>GH: Step 8 — push, post replies, resolve threads
    S->>S: Step 9.4 — wk-learn adversarial-review (one per issue class, pre-CI)
    S->>S: Step 9.5 — poll CI, loop on new findings (each cycle re-runs 9.4)
    S->>U: Step 10 — final summary
    S->>S: Step 11 — wk-retro
```

## Noteworthy

- **Database concurrency:** Step 4 requires a multi-connection probe with a failing control before refuting a
  finding. Flag swallowed errors that could let work continue after rollback.

- **Group findings by cause.** Replace divergent copies with links to the owner. Trace false findings to stale
  quoted text and queue corrections there. Revisit recurring bot findings and pause before growing an oversized PR.
  Report before/after line counts.

- **Resume after compaction:** When the session resumes from a context-compaction
  summary mid-skill, identify the last completed step, confirm the resume point,
  re-run stale sync/fetch, and never silently drop tail steps (Step 9.4 learnings,
  Step 9.5 CI loop, Step 11 retro).
- **HARD RULE — Step 5 is execution-free:** Obvious-fix items are **queued**
  into `fixes_to_apply`, not auto-applied mid-Step-5. Triage finishes before
  Step 6 executes the unified queue.
- **HARD RULE — one comment per message in Step 5:** Auto mode does not
  collapse the consultation loop. Each `judgment-required` item gets its own
  prompt + response cycle; batching is never allowed.
- **Dismissal reuses the presented rationale:** A `d` Dismiss reuses the Step 4
  `Why skip` rationale already shown for that comment — no re-ask — prompting only
  when that rationale is empty or to edit it.
- **Three comment surfaces are mandatory:** Inline review comments, review
  summary bodies, and PR conversation (issue) comments must all be fetched
  every run. Cached results from a prior invocation in the same session do not
  count — bots can post late.
- **One commit per triage unit:** Step 4's final merge/split decision defines
  the commit unit, so reviewers can trace each resolved finding without
  bundling unrelated comments. All commits push together in Step 8.
- **Adversarial-review gate before merge, not push:** Step 8 pushes
  unconditionally; any commits produced in the session must pass
  [`wk-adversarial-review`](../adversarial-review/README.md) before the PR
  merges. Blocked means no merge.
- **Bot-native reply commands are preferred:** Before drafting a freeform reply
  to a bot finding, the skill checks the bot's documented command grammar and
  uses it. Generic replies leave findings open and add noise.
- **A fix that gives a status code new meaning lists its producers first:** Mapping a code or error class to an
  outcome (e.g. a 404 read as "already removed") is checked against every route that can produce it — followed
  redirects, auth, routing misses — never only the path the finding names
  ([`wk-workstyle-error-handling`](../workstyle-error-handling/README.md)).
- **Shell/wrapper findings require runtime evidence:** Inspect the job log's
  exact rendered command and its downstream sentinel. A matching passing
  sentinel outranks static quoting speculation; aggregate green alone does not.
- **No plan-and-ask on a settled contradiction:** A new bot finding that
  contradicts an earlier-accepted fix pauses for the user only when genuinely
  unresolved; a dismissal backed by convention/schema is decided under Auto Mode
  and acted on directly, with no plan.
- **Self-review threads are excluded:** Threads where the root comment was
  authored by the PR author or the current user are skipped for triage and
  resolution — they are not reviewer feedback. Exception: the current user's
  threads from a review submitted before they joined the PR (takeover,
  co-author) or with `CHANGES_REQUESTED` are reviewer feedback and are worked.
- **HARD RULE — Step 9.4 feedback loop to adversarial-review (pre-CI-wait):**
  Every session emits one [`wk-learn`](../learn/README.md) adversarial-review
  per issue class surfaced. The capture runs **before** the Step 9.5 CI wait so
  the work happens in active foreground time. Every reviewer-caught finding is
  a coverage gap in pre-flight by definition; logging it forces the next
  [`wk-sharpen`](../sharpen/README.md) batch to fold the detection into
  adversarial-review's mechanical sweeps. The Step 9.5 loop re-runs Step 9.4
  for each cycle's newly surfaced findings.
- **Post-CI thread re-fetch:** The CI watch starts in the same turn as the push;
  when it completes, Step 3 re-runs (bot summaries included) before any "done"
  report, because review bots re-review each push.
- **Bot thread IDs rotate per push:** Unresolved threads are re-fetched right
  before every reply/resolve batch and bot threads are matched by
  `(path, finding title)`, because review bots retract and repost their threads
  on each push and a pre-push ID fails to resolve.
- **Terminal remote-state check:** Before reporting completion, re-fetch the PR
  and confirm its head, recorded reply/resolution decisions, and required CI
  state. Local commits alone never complete a PR resolution.
