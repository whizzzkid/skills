---
skill: wk-pr-resolve
date: 2026-12-10
type: surprise
severity: medium
verified-against-source: n/a
---

Review-bot threads get new IDs after every push, so saved thread IDs go stale.

**What happened:** Replies to thread IDs fetched before a push failed with "Could not resolve to a node"; the bot had retracted and reposted its findings against the new head.

**Root cause:** The bot re-reviews each push and replaces its threads.

**Suggested fix:** Re-fetch unresolved threads right before replying and match them by (path, finding title), never by a stored ID. Bound the work to one triage round per push, and refute findings by reading the code before fixing them; several bot "Majors" were already covered.
