---
title: PR description metadata preservation
class: principle
---

This file is the only place that says what a PR description rewrite keeps and what it refreshes. `wk-commit`'s
[`pr-sync.md`](../../commit/references/pr-sync.md) says when to sync; other skills link here and never restate the list.

**HARD RULE:** Before overwriting any PR description, sort every part of it into one of three groups. Where a part
is placed or who generated it (collapsed `<details>`, bot output) never decides the group.

| Group | What belongs here | On rewrite |
|---|---|---|
| **Metadata** | `Closes` / `Fixes` / `Resolves` / `Refs #N`; `Co-authored-by:` trailers; `**Build:** [...]` links; generator footer lines; any line starting with a keyword the PR system or CI bot owns | Keep verbatim. Change an issue keyword only when it is now wrong |
| **Human input** | Reviewer notes, hand-edited test plans, checkboxes a human ticked | Keep. Unsure who wrote it → ask |
| **Description content** | Everything else: summary, behavior, commit list, test steps, and any embedded prompt, spec or requirements, collapsed or not | Must match the current branch |

**Embedded prompt, spec or requirements:**

- Still describes the current design → keep it.
- Describes a replaced design → replace the block with one line saying the design was dropped and the original is in
  the edit history. A label such as "outdated" is not enough. (Review bots read the whole body and report the new code
  for missing the old requirements.)
- After a design change, check every condition the new body or code states against the source. (Conditions carried over
  from the old design read as true.)

**Why this matters:** `gh pr edit --body-file` and `gh pr edit --body` replace the entire body with no merge. Recovery is manual (prior revisions live only in GraphQL `userContentEdits`; see `wk-gh` Step 3) — silently dropping `Closes #N` means the linked issue stays open after merge; dropping `Co-authored-by:` erases contributor attribution from the GitHub commit graph.

**How to preserve:**

```bash
# Read current body before any edit; stop if the read failed or came back empty
CURRENT_BODY=$(gh pr view {number} --json body --jq .body) || exit 1
[[ -n "$CURRENT_BODY" ]] || exit 1

# Extract metadata lines
CLOSES=$(echo "$CURRENT_BODY" | grep -E '^(Closes|Fixes|Resolves|Refs) #')
COAUTHORS=$(echo "$CURRENT_BODY" | grep -iE '^Co-authored-by:')
BUILD_BLOCK=$(echo "$CURRENT_BODY" | grep -E '^\*\*Build:')

# Re-insert metadata lines at the end of the new body
```

**Scope:** This rule applies to every skill that writes a PR description:
- `wk-pr` — Step 3 post-creation description update
- `wk-pr-resolve` — Step 8 post-push description sync
- `wk-pr-update` — Stage 6 PR sync after integration
- `wk-pr-takeover` — combined description after a takeover
- `wk-commit` — post-push PR sync
