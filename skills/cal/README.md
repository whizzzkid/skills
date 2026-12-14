# wk-cal

> Use for all Google Calendar operations — fetching events, creating events in smart free slots, checking availability, and scanning for upcoming interviews.

**Version:** `2026.12.14-221507`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | "schedule a meeting", "check my calendar", "find time for X", "do I have interviews" |
| Model-invocable | automatic on: [`wk-sitrep`](../sitrep/README.md) `start` (interview prep scan) and `end` (tomorrow preview) |

## How It Works

```mermaid
flowchart TD
    A[Auth check via ToolSearch gcal] -->|MCP unavailable| B[Stop: ask user to<br/>check Gcal MCP settings]
    A -->|OK| C{Operation}
    C -->|Fetch events| D[list_events with<br/>time_min/max<br/>Extract title, attendees,<br/>links, recurrence]
    C -->|Create event| E[Collect title, duration,<br/>attendees, constraints]
    E --> F{Attendees}
    F -->|1-3| G[list_events + get_free_busy<br/>Free-marked events never block]
    F -->|4+| H[get_free_busy across<br/>all attendee emails]
    G & H --> I[Score slots by penalty<br/>Conflicts, back-to-back, lunch]
    I --> J[Present best slot<br/>AskUser to confirm]
    J --> K[create_event]
    K --> V[Re-list day: verify start,<br/>end, duration, no overlap]
    C -->|Interview scan| L[Fetch next 5 days<br/>Match interview keywords]
    L --> M[For each interview:<br/>Create 15-min prep block before<br/>Create 45-min scorecard block after]
    M --> V2[Re-list day: verify<br/>duration, no overlap]
    V2 --> N[Report scaffold status]
```

## Noteworthy

- **MCP auth is a hard gate** — if `ToolSearch("gcal")` returns no tools, the skill stops immediately; no fallback to manual date math or placeholder data.
- **Working hours are 9am–6pm** in the user's local timezone; lunch (12–1pm) is soft-protected with a scheduling penalty, never a hard block.
- **Debrief interviews skip the scorecard block** — debrief sessions are already the scorecard discussion, so only the 15-min prep block is created.
- **Slot ranking uses a penalty system** — conflicts add +3 per attendee, back-to-back adds +1, lunch window adds +2; lowest penalty wins with earlier-in-day as tiebreaker.
- **All calendar-touching skills delegate here** — [`wk-sitrep`](../sitrep/README.md) calls this skill rather than calling the Gcal MCP directly.
- **Scorecard blocks default to 45 min** (a user-stated length wins) and scan forward in 15-min steps for a window free for the full duration if the immediate post-interview slot is busy; if no same-day slot exists, it flags to the user rather than silently skipping, proposing the earliest slot that overlaps only flexible (attendee-less habit / focus) blocks — booked only on user confirmation.
- **Unanswered and tentative events count as busy** — only declined events and events marked Free free a slot; `list_events` omits Free/Busy, so a `get_free_busy` call on the same calendar reads it before any slot is called taken.
- **Every created event is verified** — the day is re-listed after `create_event` to confirm start, end, duration, and zero overlap before anything is reported as created.
