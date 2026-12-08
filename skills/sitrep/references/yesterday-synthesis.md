---
class: principle
---

# Yesterday synthesis

## Evidence window

- Resolve the previous-workday start and end once in the Step 0 zone (`$USER_TZ`;
  `bootstrap.md` → Resolve the user's timezone), never an agent-inferred one.
- Carry a source timestamp and canonical URL or record ID with every candidate.
- Keep only evidence timestamped inside the resolved half-open window.
- **Late-night spill belongs to the working day it ends.** Convert every source
  stamp to the Step 0 zone first (a tracker can stamp the prior evening in
  its own zone; a mail header carries the sender's). User-authored evidence stamped after the window's end but
  before 04:00 local the next day, and before that day's `start`, counts for
  the earlier working day: list it labelled `late, after midnight` with its
  local timestamp, and state the reclassification in Meta (plus the closed
  day's snapshot during a rollover). Never move evidence another author made.
  (Strict midnight bounds file a late batch under a gap day, so the closed day
  reads empty while its page still shows that work pending.)
- Window empty in every available domain (holiday, PTO) → step back one day at a
  time to the latest day with evidence, never past the prior live page's `date:`;
  name the day used in Meta (a no-work day is not the last worked day).
- Treat the previous snapshot and session memory as candidate leads only.
- Reject prior standup text as evidence; never copy its bullets forward.

## Available-domain sweep

- Query every connected domain below; record unavailable domains instead of
  treating them as empty.
- **GitHub:** authored PRs created, drafted, substantially updated, reviewed, or
  commented on; commits and merges.
- **Calendar and meeting notes:** meetings attended plus decisions,
  alignment, unblockings, or follow-ups. Notes live in the notes database
  *and* in auto-generated meeting-notes mail; read both before calling a
  meeting note-less.
- **Slack:** authored replies or threads that materially shaped a technical or
  strategy decision.
- **Docs and Drive:** documents created or materially edited, especially
  proposals, decision records, and meeting preparation.
- **Jira and Confluence:** work advanced, clarified, unblocked, completed, or
  updated with substantive context — by the user, proven by the changelog or
  comment author. An `updated` stamp moves on anyone's edit; identical stamps
  across many tickets signal a bulk edit, not user work.
- **Gmail:** consequential sent responses that changed a decision or unblocked
  work.

## Selection

- Apply the canonical authorship and standup privacy filters.
- Prefer outcomes, decisions, progress, and unblockings over activity counts.
- Include substantive non-terminal work; merged or completed status adds no
  priority by itself.
- Deduplicate one contribution evidenced across multiple domains.
- Cite each bullet with its canonical source URL or record.
- Rank by impact and emit the strongest 3–4 contributions, one per bullet.
- Emit `No verified accomplishments found` only after every available domain
  returns no qualifying evidence for every stepped-back day.
