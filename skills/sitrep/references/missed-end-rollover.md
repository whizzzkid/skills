---
class: principle
---

# Missed-end rollover

Canonical procedure for `start` Stage 0.5. Closing the prior live page is a
prerequisite to today's overwrite, not a separate required invocation.

## Detect closure

- Read `$LIVE_FILE`; no file or `date:` equal to `$TODAY` → skip rollover.
- User explicitly declares the stale page closed → skip rollover: no nested `end`, no snapshot, no
  `end_completed_at:`. Carry its open spans forward and note "prior day closed by user" in today's Meta
  section. Never infer this from a failed or blocked close.
- Missing, malformed, or future `date:` → stop; never guess which day to close.
- Resolve that date's snapshot before judging state.
- Close artifacts are `$LIVE_FILE`, the dated snapshot, `$WEEK_MEM_FILE`, and
  `$EMPLOYER/QPR/brag-log.md` when present. Inspect repository-wide
  `git status --short --branch`; any tracked dirty path outside this allowlist
  stops `start`. Untracked (`??`) paths outside it (local agent config, other
  tools' files) are ignored, never staged — every commit names its paths.
- Canonical close requires `end_completed_at:`, the dated snapshot,
  carry-forward heading + scrub note, and a committed marker proven by
  `git log -1 -S'end_completed_at:' -- "$LIVE_FILE"` while every close artifact
  is clean.
- Legacy close without `end_completed_at:` passes only when the snapshot,
  carry-forward heading, scrub note, and every close artifact are clean.
- Marker absent from commit history, or any dirty close artifact → rerun the
  full dated `end` flow from Stage 1. Never jump directly to Stage 8.
- Clean committed close + branch ahead → push only when every path in the ahead
  range is a close artifact; an unrelated path or failed push stops `start`.

## Run the missed close

- Save the actual-day context. Bind the nested `end` flow's logical "today" to
  the prior `date:` and bound every close-gathering query to that local calendar day.
- Derive the dated snapshot path without platform-specific `date` parsing:

  ```bash
  CLOSE_DATE="$LIVE_DATE"
  CLOSE_YEAR="${CLOSE_DATE%%-*}"
  CLOSE_MONTH_DAY="${CLOSE_DATE#*-}"
  CLOSE_MONTH="${CLOSE_MONTH_DAY%%-*}"
  CLOSE_DAY="${CLOSE_DATE##*-}"
  SNAPSHOT_DIR="$SITREP_REPO/$EMPLOYER/$CLOSE_YEAR/$CLOSE_MONTH/$CLOSE_DAY"
  SNAPSHOT_FILE="$SNAPSHOT_DIR/snapshot.md"
  SNAPSHOT_URL="http://localhost:$SITREP_PORT/$EMPLOYER/$CLOSE_YEAR/$CLOSE_MONTH/$CLOSE_DAY/snapshot"
  ```

- Run `end` Stages 1–8 with this logical date. Never read wall-clock dates for
  a nested end snapshot path, URL, announcement, or gathering window.
- On retry, re-read the existing snapshot and append only entries not already
  present; only Stage 8 writes `end_completed_at:`.
- Any failure stops `start` before today's `live.md` can be written; report the
  stop per `SKILL.md`'s stop-before-gather rule (cause, options, connectors unchecked).

## Shared gather (every rollover)

- Rollover runs → launch one fleet that serves both `end` Stage 2 and `start`
  Stage 2; never relaunch (explicit per-part bounds keep the windows apart).
  - Roster = union of both rosters, one agent per domain; prepend the subagent
    contract to each.
  - Every brief states each window as explicit half-open bounds in the Step 0
    zone (`$USER_TZ`, name + offset): one per day from the closed day up to today (closed day, each gap
    day, today). Parts B and C query only the past-day windows, part A only today.
  - Compute every epoch bound in the shell from the ISO date and zone
    (`TZ="$USER_TZ" date -j -f '%Y-%m-%d %H:%M:%S' '<date> 00:00:00' +%s`) and paste
    the printed value; tell each agent to check one bound against a known
    message timestamp. (A hand-typed bound landed an hour off.)
  - Three-part return: **A** open now (today's `start`), **B** per-day evidence,
    one block per past-day window (closed day → snapshot + brag log; latest day
    → Yesterday), **C** carry-over status (both pages' carry-forward) — each agent gets only its domain's
    pre-split, priority-ordered, capped subset (`SKILL.md` Stage 2 carry-over split).
- Gap days between the closed day and today (holiday, PTO, missed weekday) →
  add their windows to the same brief, never a second fleet (a second launch
  re-queries the same domains for no new evidence).
  - Before compiling, move each gap-day block's late-night spill into the
    closed day's block per `yesterday-synthesis.md` "Late-night spill"; the
    snapshot and Yesterday both carry the `late, after midnight` label and the
    move is noted in Meta and the snapshot.
- Date each carry-over's completion from its owning system's timestamp (ticket
  resolution, PR merge), never from the page it was toggled on (a prior page
  can record the outcome a day off).
- Sharing changes launch count only: nested `end` still runs every stage and
  commits before `start` Stage 1.

## Close checklist (run in order)

1. Marker check: `end_completed_at:` present and committed (Detect closure above) → skip; else close.
2. Count user-ticked spans (`data-done="true"`) on the stale page before any write — the user may have edited it in
   the browser since the last commit.
3. Derive the snapshot path from the page's `date:` (recipe above), never from the wall clock.
4. Write the snapshot; assert its done-item count ≥ the step 2 count (every ticked span survives the close). Re-query
   each ticked span's owning system first; still a draft → keep the tick, add a mismatch note (`SKILL.md` end Stage 3).
5. Write completed keys to the dated week registry, append brag-log entries.
6. Rewrite the page with pending spans only, carry-forward heading + scrub note.
7. Add `end_completed_at:`, commit every close artifact, then restore today's start.

## Restore today's start

- Re-run Step 0 to restore `$TODAY`, snapshot path + URL, and current-week
  registry.
- Continue at `start` Stage 1 so the scrubbed carry-forward page is the input.
- Omit the prior `end_completed_at:` when Stage 4 writes today's frontmatter.
