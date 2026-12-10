---
name: wk-sitrep
description: >-
  Unified daily ops log backed by a SilverBullet workspace — replaces the
  former morning and evening standalone skills. `start` gathers the day's inbox,
  carries forward open items, and writes a live 3-column dashboard you edit in
  the browser. Optional `end` closes the day; the next `start` closes any
  unfinished prior day first. No standalone HTML files — SilverBullet renders
  everything.
argument-hint: '[start|end]'
env-vars:
  - SITREP_REPO
  - EMPLOYER
  - GITC_ROOT
allowed-tools:
  - Skill
  - Agent
  - Read
  - Write
  - "Bash(date:*)"
  - "Bash(mkdir:*)"
  - "Bash(test:*)"
  - "Bash(ls:*)"
  - "Bash(command:*)"
  - "Bash(jq:*)"
  - "Bash(sed:*)"
  - "Bash(printf:*)"
  - "Bash(open:*)"
  - "Bash(pgrep:*)"
  - "Bash(curl:*)"
  - "Bash(silverbullet:*)"
  - "Bash(docker *:*)"
  - "Bash(gh *:*)"
  - "Bash(git *:*)"
  - "mcp__*playwright*__browser_*"
  - "mcp__claude_ai_Slack_*__*"
  - "mcp__claude_ai_Gmail_*__*"
  - "mcp__claude_ai_Gcal_*__*"
  - "mcp__claude_ai_Notion*__*"
  - "mcp__claude_ai_Gdrive_*__*"
  - "mcp__claude_ai_Gdocs_*__*"
  - "mcp__claude_ai_Github_*__*"
  - "mcp__claude_ai_Jira_*__*"
  - "mcp__claude_ai_Lattice_*__*"
model: sonnet
effort: high
model-invocable: false
user-invocable: true
license: MIT
group: rituals
metadata:
  author: whizzzkid
  version: "2026.12.10-155418"
  model:
    openai: gpt-5.6-terra
---

# Sitrep

`/wk-sitrep start` (default) at workday start; `/wk-sitrep end` optionally closes it. One persistent live page; dated
snapshots at close; no standalone HTML.

## Core hard rules

- **HARD RULE — never write outside `$SITREP_REPO/$EMPLOYER/`.** Never write `morning.md`, `evening.md`, or any sitrep
  file into cwd or `$WK_SKILLS_HOME`.
- **HARD RULE — no interactive triage.** Compile-only (gather → render → write → open); never `AskUserQuestion` to
  keep/skip/resolve; write items unconditionally as `data-done="false"` spans; user edits in browser. The connector
  report is in-response, never a prompt.
- **HARD RULE — recompute every weekday from its date.** Derive every day-of-week label (page, snapshot, standup)
  from the ISO date (`date -j -f %Y-%m-%d <d> +%a`; GNU: `date -d <d> +%a`). Source disagrees → write the computed
  day, note the correction; agent- and message-supplied weekdays are claims.
- **HARD RULE — never assert missing without checking.** `Read`/`ls` the path first; unchecked → "I have not read X",
  not "X is missing."
- **HARD RULE — publish first, report connector gaps after.** A missing, unauthenticated, permission-denied, or blocked
  connector never stops the run: write, verify, and commit the page from the domains that answered; never abort or
  wait for instruction first.
  - **Label every gap on the page.** Meta lists each gap connector + failure kind; the affected section says
    "⚠️ {connector} unavailable — not reverified". Preserve its items' `data-done`/carry-over; never claim an outcome
    from a missing domain; brag-log entries need evidence from an available domain.
  - **Report after publish.** Final response ends with `Connector gaps`: per connector — failure kind (no tool / auth
    required / permission denied / blocked), affected sections, fix CTA (re-auth link or command). Mark optional
    connectors `(optional)`. No gaps → omit the block.
  - **Stop before gather → stop report, never a bare halt.** Any stop before Stage 2 (dirty tree, bad `date:`, failed
    close or push, runtime absent) ends the response with the exact cause (every dirty path), options (commit /
    stash / discard, or the fix), and `Connector gaps: unchecked — gather never ran` (an omitted block reads as "no
    gaps"). Offer a push notification when a notify tool is available.
  - **Optional connectors** (DX): absent → skip their sections silently on the page; never a gap CTA beyond the
    `(optional)` line.
  - **User waivers only, never agent-inferred.** Connectors in `.sitrep.yml` `waived_connectors:` (written only when the
    user waives "for all runs") plus any waived for this run drop out of the report; echo every waiver in Meta.
  - **Offer migration in the report.** Gap connector + an available same-domain connector → offer "migrate roster"
    beside "waive once" / "waive always"; on user confirm, edit the skill source in one pass (roster agent line,
    ToolSearch hint, `allowed-tools`, Requirements MCP list). Never migrate on inference.
- **HARD RULE — push only to an approved destination.** Never `git push` until Step 0's push-destination gate sets
  `PUSH_ALLOWED=1`: `origin`'s owner must be in `.sitrep.yml` `push_owners:` (else `$GITHUB_ORG`). Unset list, no
  remote, or any other owner → commit locally, skip every push this run, tell the user to move the repo to an
  employer-managed org. Private visibility is not approval (a personal account's private repo is a personal
  destination; the page holds work data).
  - Keep confidential figures (spend, cost, forecasts) out of the page and snapshots; link the source system.

References: layout/spans/urgency/nesting/styles/patching
[`rendering-contract.md`](references/rendering-contract.md) (HTML-block mechanics via
[`wk-silverbullet`](../silverbullet/README.md)); span + toggle handler
[`checkbox-span-handler.md`](references/checkbox-span-handler.md); dismissed-items week JSONL
[`dismissed-registry.md`](references/dismissed-registry.md).

## Step 0: Bootstrap (both sub-commands)

Resolve `$SITREP_REPO`, `$EMPLOYER`, `$SITREP_PORT` (`.sitrep.yml` wins), export `$TODAY`, `$LIVE_FILE`,
`$SNAPSHOT_FILE`, `$SNAPSHOT_URL`, `$WEEK_MEM_FILE`, `mkdir -p` parents, set `PUSH_ALLOWED` (push-destination gate),
ensure SilverBullet serving. Absolutize `$SITREP_REPO` first (relative → against the `.sitrep.yml` dir); never assume
it equals its git toplevel (may be a parent repo). Recipes:
[`bootstrap.md`](references/bootstrap.md).

- **A failed probe is not a negative result; probe the CLI before the daemon.** Served = HTTP answer on
  `$SITREP_PORT`. No `docker` CLI → install/link gap ([`wk-docker`](../docker/README.md) Pre-Flight), never a
  runtime start/restart; failing `docker info` with the CLI = runtime down, never "no container": compose file present
  → [`wk-colima`](../colima/README.md), then `docker compose up -d`; "not installed" only with no compose file and no
  `silverbullet` binary. `SB_STATE` matrix + why: bootstrap.md.
- **Resolve the user's zone once; derive every date and bound from it.** The primary calendar's zone wins (IANA
  field, else the offset on its timed events) over the shell zone; no calendar → shell zone, Meta says "zone
  unverified". Mail-header offsets are the sender's, never evidence. Compute `$TODAY` and every epoch bound from it;
  state zone + offset in Meta and every brief; agents convert stamps, never re-derive bounds. Zone ≠ prior page's →
  convert every carried clock time and relabel the zone in section headers (carried text embeds the old zone).
  Recipe: bootstrap.md.

## Sub-command: start

- **Stage 0.5 — Close unfinished prior day.** **HARD RULE — close before overwrite.** Prior `date:` with no valid end
  state → full `end` flow first; failure stops `start`. User explicitly declares it closed → skip the rollover, carry
  its open spans, note it in Meta. Any rollover → one shared gather for both flows, one window per day (epoch bounds
  shell-computed in the Step 0 zone, never hand-typed); user late-night spill (before 04:00 in that zone) counts for
  the closed day, labelled `late, after midnight`. Dirty tracked non-artifact → stop; untracked → ignore, never stage.
  Details: [`missed-end-rollover.md`](references/missed-end-rollover.md).
- **Stage 1 — Load previous live.md.** Read `$LIVE_FILE`: open `data-done="false"` → carry-over, completed → count.
  Canonical state is `data-done` (legacy glyphs read-only). Resolve previous working day from frontmatter. Read
  `$PREV_SNAPSHOT_FILE`; treat `## Achievements` as candidate evidence, never freshness waiver.
  - **Same-day re-run** (`date:` = `$TODAY`) → regather every domain, or state in Meta and the response that the
    earlier gather (and its time) was reused; never present it as fresh.
- **Stage 2 — Gather in parallel.** 5 agents; prepend
  [`subagent-contract.md`](references/subagent-contract.md), append
  [`yesterday-synthesis.md`](references/yesterday-synthesis.md); separate previous-workday from today.
  - **Slack:** unread DMs/mentions, open threads, announcements (ToolSearch `"slack"`).
  - **Gmail:** unread needing reply, sent without reply, announcements (ToolSearch `"gmail"`).
  - **Meeting notes come from mail too.** The Gmail agent also returns every auto-generated meeting-notes mail in the
    window (notes-bot sender, subject naming the meeting), body read: decisions + the user's action items per meeting.
    Empty notes database → inconclusive until that mail is checked; never link one unread. Same in `end`.
  - **Calendar + Notion + Drive:** today's meetings with agendas and Notion notes; interviews lacking prep/scorecard
    (data only — Stage 2c creates). ToolSearch: `"gcal"`, `"notion"`, `"gdrive"`.
  - **GitHub:** PRs needing review (`--draft=false`), your open PRs with failing CI/comments, assigned issues, mentions.
    All `gh` requires `--owner="$GITHUB_ORG"`. ToolSearch: `"github"`. **HARD RULE — verify authorship** via
    `gh pr view --json author`, never infer. Sweep unsubmitted reviews (`state: PENDING`, org-wide) with one batched
    GraphQL `reviews(states: PENDING, author:)` over candidate PRs (not `gh search`); return each draft's review URL,
    comment count and PR state (open vs merged/closed orphan).
  - **Jira + Confluence:** assigned tickets, mentions, Confluence mentions. ToolSearch: `"jira"`, `"confluence"`. Always
    run the full open-ticket sweep `assignee = currentUser() AND statusCategory != Done ORDER BY updated DESC`; surface
    `In Review`/`Blocked`/`On Deck`, past-due, merged-but-open candidates; no-activity tickets → `## 🗂 Jira backlog`.
    **Activity = user-authored change.** `updated` moves on anyone's edit: count a ticket as the user's work only for a
    user-authored changelog entry or comment in the window; many tickets sharing one stamp = bulk edit.
  - **Brief exact tool names, not just keywords.** Load each roster connector's schemas once in main
    (`select:<name>,…`); give every agent its exact names beside the keyword. **Split carry-over rechecks** by domain,
    capped, never the whole index; still-unchecked items keep prior text tagged "not reverified", never shown checked.
    Both, and why: [`subagent-contract.md`](references/subagent-contract.md#orchestrator-dispatch).
  - Block handling: OAuth soft blocks degrade with CTA; `tool_unavailable` → replay in main; still toolless = missing
    connector. Hook-rejected or failed calls (`blocked_calls`) → replay each in main, narrow and field-limited, before
    compiling; still failing (429) → its items "not reverified". CLI `command not found`/unset env var = gap only
    after the contract's `$HOME/.profile` retry. Truncated result → never compile as complete; re-request per the
    contract.
  - Cross-tracker pending-on-me: one merged view; compare carry-over status vs previous `live.md`, prefix
    changes `🔁 {old}→{new}`; sort by native priority (missing → lowest); `⏳` per rendering contract.
- **Stage 2b — Auto-transition merged-PR tickets.** `start` only, before writing `live.md`: tickets in
  `In Review`/`Ready for Review` with linked PR merged within 14 days → `Done`. Re-read each PR's merge state yourself
  just before transitioning, never from an agent's snapshot (PRs merge while agents run). Denial → block-register key,
  render `🔁 blocked N days` in ASAP. Render as `data-done="true"` `⚙️ Auto-Actions`.
- **Stage 2c — Create missing interview prep blocks.** Per interview lacking prep/scorecard →
  [`wk-cal`](../cal/README.md): 15-min prep before, 45-min scorecard after (user-stated length wins; scan forward on
  busy slots). Done only after `wk-cal`'s post-create re-list confirms duration and zero overlap; else warn item,
  never a done span. No free slot → warn item with `wk-cal`'s flexible-block placement. A `draft` scorecard in the
  hiring system is unsubmitted → still owed, never done.
- **Stage 3 — Compile open items.** Merge agent results + carry-over; drop completed + dismissed; survivors →
  `data-done="false"` spans. Inventory (skip empty): Carry-over, Meeting Prep, Slack, Email, GitHub, Jira,
  Confluence. Sort + mark urgency per rendering contract.
  - **Important: prevent noise at the source, prune as backstop.** Agents omit handled, not-the-user's, FYI, stale
    and unreadable items (contract's waiting-on-user clause); then run every filter in
    [`noise-filters.md`](references/noise-filters.md) over agent output **and** carry-over: register each
    drop, counts in Meta, never drop a still-owed artifact.
- **Stage 4 — Write live.md.** Re-read `$LIVE_FILE`; keep `data-done="true"` spans; prefer `Edit` over `Write`.
  Columns (`sitrep-row`/`sitrep-col`): **col1** Calendar + Slack + Email; **col2** Needs attention now (first) +
  ASAP + GitHub Inbox + Auto-Actions + Jira; **col3** Meta + Standup + This Week + Notes + Backlog. Frontmatter:
  `date`, `employer`, `generated_with`, `generated_at`. Sequential `data-t` IDs.
  - **Important: actionable means checkbox.** Every item the user must act on — each link in a link list included — is
    its own `st-item` with an `st-cb` and `data-t`. Action sections sit directly under ASAP, one short line per item.
  - **Info lines are spans too:** each non-actionable line (meeting, FYI, sub-heading) is a checkbox-less
    `st-item st-info`; only a section's `**bold**` header stays bare; never raw text or `<br>`-terminated lines (why:
    [rendering contract](references/rendering-contract.md#non-actionable-content)).
  - **HARD RULE — GitHub Inbox.** One col2 section lists everything on GitHub waiting on the user, one checkbox item
    per link (`st-item st-nested`, `[repo\#N: title](url) — note`): merges, review requests (allowlist vs other repos);
    PENDING drafts live in Needs attention now only. Open PRs only: drop merged, closed and approved PRs and every
    orphan draft on them. Never a bare count or a prose run of PR numbers.
    - **Approved = any reviewer's approval**, per Stage 7's test ([`auto-review.md`](references/auto-review.md));
      `REVIEW_REQUIRED` (user still a required owner) keeps it. A carried "your PR" line keeps that label only once `gh pr view --json author`
      confirms it; else re-file as a review item or drop as not the user's.
  - **HARD RULE — Needs attention now.** First col2 section (above ASAP), `**🚨 Needs attention now**`, open checkboxes
    in three groups: this run's review drafts (Stage 7); pending drafts (own / awaiting review; live from the Stage 2
    GraphQL sweep, never carried); items blocking others or due today (moved, not copied; re-read live state in main
    just before writing, never agent output). Empty group → info line saying none + count checked. Layout,
    write-back: [`needs-attention.md`](references/needs-attention.md).
  - **Generate spans; never hand-type them.** Emit item spans from an inline generator over the compiled items (e.g. a
    `jq` filter on stdin — no script file, per the write-scope HARD RULE): sequential `data-t`, canonical
    handler and copy-block markup verbatim, `#` → `\#`, every `<`/`>` in item text → braces or a dash; assert no span
    text holds `<` outside canonical markup before writing. `end` Stage 5 and every post-commit patch (Stage 7
    write-back) reuse it, named fields, never a second helper
    ([why](references/rendering-contract.md#patching-an-existing-page)).
    - **jq traps:** advance a counter with `.n += 1 | . as $s` — `(.n += 1) as $s` leaves `.` un-incremented, so every
      span repeats one `data-t`. Literal text swaps use `split($old) | join($new)` after asserting `$old` occurs
      (abort on a miss), never `sub`/`gsub` (regex: a `(` errors). Row loops: `while read -r a b`, never zsh
      `set -- $r` (no word-split; [`wk-workstyle-shell`](../workstyle-shell/README.md)).
    - **Line checks strip the final newline first.** Build the page in a variable, run every assertion, write only on
      all-pass; split lines after removing the trailing newline (its empty tail reads as a blank line, aborting a
      valid page).
  - **Mostly carry-over → transform the prior page in place, don't regenerate**, keyed by `data-t` (new spans from the
    generator); carried handler bytes must equal the canonical recipe, else regenerate that span. Resolve every target
    index up front (inserts highest-first); after a rollover close, transform the pre-close page (close commit
    separate). Patch via shell parameter substitution, never `sed`/`awk`; multi-line via `nl=$'\n'`. Assert before
    writing: each insertion anchor matches exactly one line; each substitution target exists (miss → abort); `\#`
    count before = after (else re-patch); no stray literal `\n` outside the copy-block line; every `data-t="t` unique
    and alone on its line; renumbered from `t1`. Why/recipe:
    [`rendering-contract.md`](references/rendering-contract.md#patching-an-existing-page).
- **Stage 4b — Standup snippet.** Col3, canonical rich-copy block
  ([`standup-copy-block.md`](references/standup-copy-block.md)); format via [`wk-slack`](../slack/README.md)
  §Standup Snippet.
  - **HARD RULE — Yesterday is date-bounded multi-source synthesis.** Apply
    [`yesterday-synthesis.md`](references/yesterday-synthesis.md); reject prior standup/session memory.
  - **Yesterday:** 3-4 top-impact outcomes with PR URLs. **Today:** top 3-4 ASAP. **Blockers:** always, `None` if empty.
  - Apply `wk-slack` privacy filter + formatting; verify skin-tone emoji survive.
- **Stage 5 — Verify render, then open.** **HARD RULE — gate the "Live page ready" announcement on a verified render.**
  `open` confirms nothing; containment alone cannot fail on columns nested inside each other (`closest('.sitrep-col')`
  and scoped counts stay true). Before announcing, `browser_navigate` → `browser_evaluate`, all must hold:
  - **Geometry:** exactly 3 non-empty `.sitrep-row > .sitrep-col` (direct children), zero `.sitrep-col .sitrep-col`,
    and distinct, strictly increasing `getBoundingClientRect().left` across the three.
  - **Containment, not presence:** every `.st-copy-block`/`.st-item` inside a column (scoped count = global count).
  - **Checkboxes:** zero `.st-item:not(.st-info)` without an `.st-cb`; every `.st-cb` `data-done` is exactly `true` or
    `false` (structure checks pass a span whose attribute holds item text).
  - **Text:** `document.body.innerText` holds no literal `&lt;`, `&gt;`, or `&amp;` (entities render undecoded).
  - **Screenshot:** `browser_take_screenshot` and confirm three side-by-side columns.
  - `false` → fix the markup per `wk-silverbullet` Step 6. Never reshape content to pass a clause; a clause that
    rejects canonical markup is the defect — fix the clause.
  - Verify standup copy per [`standup-copy-block.md`](references/standup-copy-block.md). `browser_close`
    before `open`, then announce "Live page ready — {X} items, {Y} meetings, {Z} carry-overs."

  ```bash
  open "http://localhost:$SITREP_PORT/$EMPLOYER/live.md"
  ```

- **Stage 6 — Commit and push.**

  ```bash
  git -C "$SITREP_REPO" add "$LIVE_FILE"
  git -C "$SITREP_REPO" commit -m "chore(sitrep): 📋 start $TODAY — {N} items, {M} meetings"
  if test "$PUSH_ALLOWED" = 1; then git -C "$SITREP_REPO" push; else echo "push skipped: origin owner not approved"; fi
  ```

- **Stage 7 — Auto-launch PR reviews.** One detached plain-git review worktree per PR awaiting review (never a user
  alias), rendered as done `⚙️ Auto-Action` replacing the placeholder line in place. Pending draft only — never
  submit/approve/request changes. **Important: re-read live state in main, never from the gather snapshot** —
  `gh pr view <n> --json state,reviewDecision,latestReviews` right before dispatch and again before writing its draft
  back: merged, closed or approved → no review, no listed draft (reviews run hours after gather). `/wk-pr-review` **light** mode; orchestrator `open`s each draft's review URL;
  reserve slots for nested workers. **Important: write drafts back** — patch each posted draft into Needs attention now
  as an open item, re-run the Stage 5 gate, commit and push again (a done ⚙️ launch line hides the draft). Mechanics,
  why: [`auto-review.md`](references/auto-review.md). Then invoke `wk-learn sitrep` (own response, per end
  Stage 8); end the response with the `Connector gaps` report.

## Sub-command: end

- **Stage 1 — Read live.md.** Extract completed/open `data-done` spans, notes, standup. Absent → continue from agents.
- **Stage 2 — Gather in parallel.** 7 agents with
  [`subagent-contract.md`](references/subagent-contract.md):
  - **GitHub/git:** today's commits, PRs created/merged/reviewed, closed issues.
  - **Calendar + Notion:** meetings with decisions/actions; tomorrow's prep.
  - **Slack:** unanswered DMs/mentions, notable contributions. **Gmail:** unreplied mail, notable outgoing, meeting-notes
    mail (per `start`).
  - **Lattice:** pending feedback with deadlines, new feedback.
  - **Jira + Confluence:** user-authored activity (per `start`), unanswered comments, Confluence mentions. Full sweep:
    `assignee = currentUser() AND statusCategory != Done`.
  - **DX (optional):** review turnaround, cycle time, deploy frequency vs averages; unavailable → omit DX sections.
- **Stage 3 — Compile into two buckets.** Historical → snapshot (done items, meeting notes, achievements, feedback, DX,
  stats); pending → live.md (tomorrow's prep, untracked actions, unanswered items, Lattice requests, DX improvements,
  confirmed pending spans). Cross-validate pending against external state (GitHub merged, Jira Done, Calendar occurred,
  Slack replied); ambiguous → pending; drop items with no link.
  - **Cross-validate ticked spans too.** Re-query each `data-done="true"` span's owning system; still non-terminal
    (draft, unsubmitted) → keep the tick in the snapshot, add a one-line mismatch note there and in the next page's
    notes; never re-open it unprompted (tick = user intent; source = evidence). A ticked review launch whose draft is
    on a merged/closed PR is an orphan → same note, never a clean completion.
- **Stage 4 — Write snapshot.md.** Historical only; existing → merge, don't overwrite. Authorship: the user's only when
  `gh pr view --json author` confirms author/co-author/primary approver; enumerate via `gh search prs --author @me`.
  Template: [`snapshot-template.md`](references/snapshot-template.md). Append QPR-worthy items to
  `$SITREP_REPO/$EMPLOYER/QPR/brag-log.md`.
- **Stage 5 — Rewrite live.md.** Re-read first; write completed keys to `$WEEK_MEM_FILE`; rewrite pending only (drop
  completed + date-specific FYI); re-number `data-t` from `t1`. Columns: **col1** prep, **col2** carry-forward +
  follow-ups + DX, **col3** notes. Record `end_completed_at:`.
- **Stage 6 — Open snapshot.** `open "$SNAPSHOT_URL"`; announce done/carried/documented counts.
- **Stage 7 — Distill learnings.** `$WK_SKILLS_HOME` set + unprocessed learnings → [`wk-sharpen`](../sharpen/README.md),
  highest severity first, cap 5.
- **Stage 8 — Mark complete, commit, push.** Add `end_completed_at: {ISO_8601_UTC}` to `$LIVE_FILE` (gaps do not
  withhold it); commit and push; then invoke `wk-learn sitrep`; end the response with the `Connector gaps` report.
  - **Skill call in its own response, after the commit output is read** — never batched with the patch/commit shell
    call (the learning must see the final commit/push outcome; a batched Skill call got no permission verdict).

  ```bash
  BRAG_LOG="$SITREP_REPO/$EMPLOYER/QPR/brag-log.md"
  git -C "$SITREP_REPO" add "$LIVE_FILE" "$SNAPSHOT_FILE"
  test ! -f "$WEEK_MEM_FILE" || git -C "$SITREP_REPO" add "$WEEK_MEM_FILE"
  test ! -f "$BRAG_LOG" || git -C "$SITREP_REPO" add "$BRAG_LOG"
  git -C "$SITREP_REPO" commit -m "chore(sitrep): 📸 end $TODAY — {N} done, {M} carried forward"
  if test "$PUSH_ALLOWED" = 1; then git -C "$SITREP_REPO" push; else echo "push skipped: origin owner not approved"; fi
  ```

## Requirements

- QPR season: once-per-day nudge, never blocking: [`qpr-nudge.md`](references/qpr-nudge.md).
- Env: `$SITREP_REPO`, `$EMPLOYER`, `$SITREP_PORT` (default `3000`), `$GITHUB_ORG`, `$GITC_ROOT` (default `$HOME/gitc`).
  Tools: `jq`, `curl`; `silverbullet` CLI or docker-compose serving `$SITREP_REPO`.
- MCP: Slack, Gmail, Calendar, Notion, Drive, Docs, GitHub, Jira, Lattice; DX optional.
