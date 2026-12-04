---
class: principle
---

**Rule:** The auto-mode same-turn proceed exception applies only when scope is
unchanged since the approving prompt AND the plan carries no `[HUMAN-IN-LOOP]`
step, open question, or assumed default the user has not seen. Otherwise the plan
is the final content of a turn-ending message. When proceeding same turn is
allowed, re-state the plan summary at the end of the turn's final message.

**Why:** A plan posted at the top of a turn that then runs many tool calls
(commits, push, PR) scrolls away under tool output — the user never sees it. A
follow-up message that expands the task is new scope the original directive
never approved, and open decisions or defaults the user would object to land
unreviewed.

**Where:** Step 5 (Present and Wait for Approval), sub-bullet under the approval
HARD RULE.
