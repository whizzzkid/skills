---
skill: wk-plan
date: 2026-12-04
type: correction
severity: high
verified-against-source: n/a
---

A plan presented in the same message that starts execution is not seen by the user — end the turn on the plan.

**What happened:** The original prompt said "plan and start work", so the agent treated it as auto-approval, posted
the plan summary, and immediately continued with many tool calls (commits, push, PR). The plan scrolled away under
tool output; the user later asked "you never showed me the plan, did you?"

**Root cause:** Step 5's "auto mode + unambiguous imperative = present and proceed same turn" was applied even though
scope had changed mid-session (a follow-up message expanded the task) and the plan carried open questions and
privacy-sensitive defaults. A plan followed by a long tool run is effectively invisible.

**Suggested fix:** In Step 5, the same-turn proceed exception applies only when scope is unchanged since the original
prompt AND the plan has no `[HUMAN-IN-LOOP]` defaults. Otherwise the plan must be the final content of a turn-ending
message. When proceeding same-turn is allowed, re-state the plan at the end of the turn's final message too.
