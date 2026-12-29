# wk-sitrep

**Version:** `2026.12.29-185806`

Unified daily ops log backed by a SilverBullet workspace. Replaces
the former morning and evening standalone skills — no standalone HTML files,
no per-day live directories, and dated snapshots at close.

## Sub-commands

- `/wk-sitrep start` — workday start: gathers the current inbox and
  previous-workday contribution evidence via 5 parallel agents. If the prior
  live page was never closed, `start` first runs the complete dated `end` flow
  (one shared agent fleet serves both, with an explicit, shell-computed window per day across
  any holiday or PTO gap); a failed close blocks today's overwrite. It then carries open items forward,
  compiles `$SITREP_REPO/$EMPLOYER/live.md`, verifies the 3-column layout,
  opens it in the browser, and auto-launches a `/wk-pr-review` subagent (in a
  detached plain-git worktree, never an editor-launching alias) for each PR awaiting
  your review in a locally-cloned `$GITC_ROOT/$EMPLOYER/<repo>`. Those reviews are
  left as unsubmitted drafts, so every run re-sweeps your own `PENDING` reviews
  org-wide and re-surfaces them until you submit or discard them. Reviews run in
  `light` mode, skip PRs already merged, closed or approved (any reviewer's
  approval counts unless your review is still required; re-read live in the
  main context before dispatch and again at publish, never from the gather
  snapshot), and each posted draft is opened for you; drafts
  on merged or closed PRs are never listed. Because the reviews finish after the
  page is committed, `start` then writes each new draft back into the page as an
  open item, re-verifies the render, and commits and pushes again.
- `/wk-sitrep end` — optional workday close: runs 7 parallel agents, writes a
  historical snapshot to `$EMPLOYER/YYYY/MM/DD/snapshot.md` (completed
  items + notes only), then rewrites `live.md` to hold all pending work for
  tomorrow and includes `end_completed_at` in the final close commit.
- `/wk-sitrep` (no arg) — defaults to `start`.

No interactive triage — the user resolves items directly in SilverBullet. Connector
gaps never interrupt the compile-only flow: the page publishes first and the gaps are
reported afterwards in the response.

## Key Design

- **Live page** (`$EMPLOYER/live.md`) — persistent checkbox page you edit in
  the browser; owns **all pending work**. Open items carry forward
  automatically; done items are stripped to the snapshot at end-of-day. The
  `date:` frontmatter identifies the working day; `end_completed_at:` records a
  completed close. No separate state file is used.
- **Snapshot** (`$EMPLOYER/YYYY/MM/DD/snapshot.md`) — **historical record
  only**: completed items, achievements, meeting notes, feedback, DX
  metrics. Never holds pending `[ ]` items. Feeds
  [wk-self-perf](../self-perf/README.md).
- **SilverBullet formatting** — `#` in link text is escaped (`repo\#N`),
  links use full PR titles, items sort by urgency (🔴/🟡/🟢) with
  `**📅 date**` due-dates. Every weekday label is recomputed from its date
  before writing; a source or agent weekday that disagrees is corrected and
  the correction noted.
- **One user zone per run** — Step 0 resolves your zone from the primary
  calendar (shell zone only as a flagged fallback; mail-header offsets never
  count), and every date, window bound and late-night cutoff derives from it.
  Meta and every agent brief state the zone and offset.
- **Actionable means checkbox** — every item you must act on, each link in a
  list included, is its own checkbox item; action sections (such as the
  GitHub Inbox of merges and review requests) sit directly under ASAP, one
  short line per item. Non-actionable lines are checkbox-less `st-info` spans,
  never raw text. The render check fails on any checkbox-less item that is not
  `st-info`.
- **Needs attention now** — the first middle-column section is a checklist of
  review drafts created this run, older pending drafts (on your own PRs and on
  PRs awaiting your review), and items blocking someone else or due today. It
  is rebuilt live every run, each item appears only there, and every
  blocking-others item is re-read live just before writing.
- **Slack follow-ups** — check your posts and replies from the previous seven days through now, plus older
  open threads. **Needs my response** lists your actions. **Replies received** summarizes substantive answers
  even without a mention. **Still waiting** tracks unanswered questions. The latter two are informational.
  Indexed search can recover replies but cannot verify unread status or guarantee full coverage.
- **Noise prevented at the source** — only work waiting on you becomes an
  action: no handled, not-yours, stale (21+ days idle) or lapsed
  items, FYI in a separate short list, unreadable content as a count, one item
  per link, and no urgency glyphs (the orchestrator assigns them). Carry-over
  rechecks return a status per item.
- **Noise pruning as backstop** — before writing, agent output and carry-over
  pass the same filter table (duplicates, stacked glyphs, handled, not-yours,
  FYI, lapsed, expired). Every drop goes to the weekly dismissed registry so a
  re-gather cannot resurrect it, Meta records the counts, and a still-owed
  artifact is never pruned.
- **Layout-geometry render gate** — before "Live page ready", the check asserts
  the three columns are direct children of the row with distinct, increasing
  left edges (containment alone passes on nested columns), and takes a
  screenshot, that page text holds no literal HTML entities (SilverBullet
  renders them undecoded), and that every checkbox's `data-done` is exactly
  `true` or `false`. Spans patched in after the first commit come from the same
  generator, never a one-off helper. A same-day re-run regathers or says the earlier gather was reused.
- **Validation cleanup** — every attempt closes only its own session or tab, even on failure or cancellation.
  The live page opens after confirmed cleanup; failed closes are reported.
- **SilverBullet rendering** — no standalone HTML files are generated;
  `live.md` contains SilverBullet HTML blocks that the browser renders.
- **Standup copy** — copies rich HTML to preserve the three-level list
  hierarchy, falls back to plain text, and reports `Copied ✓` or
  `Copy failed` visibly.
- **SilverBullet server** — the skill verifies the server answers over HTTP
  and, if not, starts it: a stopped container runtime is started via
  [`wk-colima`](../colima/README.md) and the compose service brought up,
  else the local `silverbullet $SITREP_REPO` binary runs. A missing `docker`
  CLI is reported as an install/link gap (fixed per
  [`wk-docker`](../docker/README.md)), never treated as a stopped runtime.
- **Yesterday synthesis** — validates evidence inside the previous-workday
  window across every available work source (an empty window steps back to the
  latest day with evidence, never past the prior page), then ranks outcomes, decisions,
  progress, and unblockings without preferring terminal tracker events. A Jira
  ticket counts as the user's work only when the changelog or comment author is
  the user — an `updated` stamp moves on anyone's edit, including bulk edits.
  The user's own late-night work stamped after midnight (before 04:00 local)
  counts for the working day it ends, labelled `late, after midnight` and noted
  in Meta, so a late batch never lands under a gap day.
- **Exact tool names in briefs** — the orchestrator loads each roster connector's
  schemas once by exact name before dispatch and hands every agent those names
  beside the keyword hint, since a keyword search can surface only auth stubs and
  report a false `tool_unavailable`.
- **Meeting notes from mail** — the Gmail agent also reads every auto-generated
  meeting-notes mail in the window for decisions and the user's action items; an
  empty notes database is inconclusive until that mail is checked, and a notes
  mail is never linked unread.
- **Unavailable gathering domain** — replay its complete prompt in the main
  context, including query windows, outputs, and dependent actions before
  compiling. Calendar fallback records the five-day interview scan plus created
  block links or a no-slot/write-access result.
- **Blocked calls replayed in main** — a gathering agent whose call is rejected by a
  hook, gateway, or rate limit records it in `blocked_calls` and finishes its other
  queries; the orchestrator re-runs each blocked query in main, narrow and
  field-limited, and labels anything still failing "not reverified". Every main
  replay bounds each query by a closed date range (start and end) and, where the
  items are known, a title filter.
- **Interview blocks** — a 15-min prep block before and a 45-min scorecard block
  after each interview (a user-stated length wins), created via [`wk-cal`](../cal/README.md); a block
  renders as done only after the calendar is re-listed and the block's duration
  and zero overlap are confirmed. No free slot → a warn item carrying the cal skill's
  proposed flexible-block placement; a `draft` scorecard renders as still owed.
- **Pre-close page feeds the transform** — after a rollover close, the start transform reads the page as it was before
  the close (the close adds lines), and every insertion anchor must match exactly one line.
- **Safe in-place patches** — line patches use shell parameter substitution (never
  `sed`/`awk`, which strip `\#` escapes); multi-line patches put the newline in a
  variable first, then the page is checked for stray literal `\n` text (outside
  the copy block) and unique, line-separated `data-t="t` attributes.
- **Publish first, report gaps after** — a missing, unauthenticated,
  permission-denied, or blocked connector never stops the run. The page is written,
  verified, and committed from the domains that answered; each gap is labelled in
  Meta and in the affected section, and the final response ends with a
  `Connector gaps` report (failure kind, affected sections, re-auth CTA).
- **No silent stops** — a stop before the gather (dirty tree, bad `date:`, failed
  close or push, runtime absent) still ends with a stop report: the exact cause,
  the remedy options, and an explicit "connector status unchecked" line.
- **Optional connectors** — DX is optional: when unavailable its sections are
  omitted and it appears in the report only as `(optional)`.
- **User waivers** — a connector the user waives (for all runs via
  `waived_connectors:` in `.sitrep.yml`, or for this run) drops out of the gap
  report, and a stale page the user declares closed skips rollover. Every waiver is
  echoed in the page's Meta section; the agent never infers one.
- **Missed-close checklist** — a rollover counts the user-ticked spans first and asserts the snapshot keeps them all
  before marking the prior day closed.
- **Ticked-span cross-check** — every close re-queries the owning system for each user-ticked span; one still in
  draft keeps its tick but gets a mismatch note in the snapshot and the next page, never a silent re-open. A ticked
  review launch whose draft sits on a merged or closed PR gets the same note, never a clean completion.
- **Connector migration** — when a gap connector's domain is covered by another
  available connector, the report also offers "migrate roster"; on user
  confirmation the skill's roster, ToolSearch hint, allowed-tools, and
  requirements list are edited together.
- **Push-destination gate** — commits always land locally, but `git push` runs
  only when the workspace repo's `origin` owner is in the approved set
  (`push_owners:` in `.sitrep.yml`, else `$GITHUB_ORG`). A missing list, missing
  remote, or any other owner — including a private repo under a personal
  account — skips the push and tells the user to move the repo to an
  employer-managed org. Confidential figures (spend, forecasts) stay out of the
  page and snapshots.
- **Degraded run** — gaps *inside* an available domain still render: every
  unavailable source is labelled, checkbox state and carry-over survive, stale
  dated meeting lines are dropped, no unverified outcome is claimed, and accrual
  artifacts are withheld until full evidence can be reconciled.
- **Split carry-over rechecks** — the prior-page index is pre-split per domain, ordered oldest/highest-priority
  first, and capped per agent; an item no agent reached keeps its text tagged "not reverified".

## Environment

| Var | Purpose | Default |
|-----|---------|---------|
| `$SITREP_REPO` | Path to SilverBullet workspace repo | required |
| `$EMPLOYER` | Org slug for path scoping | required |
| `$SITREP_PORT` | SilverBullet server port | `3000` |
| `$GITHUB_ORG` | GitHub org scope for `gh` commands; fallback approved push owner | required |
| `$GITC_ROOT` | Local clone root for auto-launched PR reviews | `$HOME/gitc` |

## Integrations

- Data gathering delegates to the same 5 (start) / 7 (end) parallel agents
  as the former morning and evening standalone skills.
- QPR-worthy achievements are appended to
  `$SITREP_REPO/$EMPLOYER/QPR/brag-log.md` — consumed by
  [wk-self-perf](../self-perf/README.md).
- When SilverBullet runs via Docker, a `docker-compose.yml` change is
  followed by `docker compose down && up -d` after push.
- A stopped container runtime is started via
  [wk-colima](../colima/README.md) before `docker compose up -d`.
- Gathering agents retry a `command not found` or unset env var once with
  `$HOME/.profile` sourced before reporting the domain unavailable.
- In-place page transforms resolve every target line index before the first
  edit, mark drops with a sentinel, and insert from the highest index down.
- A clipboard readback during copy verification runs under a timeout; a hang
  is reported as unverified rather than waited on.
