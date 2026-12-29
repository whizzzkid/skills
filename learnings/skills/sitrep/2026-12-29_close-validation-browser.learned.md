---
skill: wk-sitrep
date: 2026-12-29
type: correction
severity: medium
verified-against-source: yes
---

Close the temporary validation browser before opening the user's live page.

**What happened:** Repeated runs left a separate browser window open after checking the dashboard.

**Root cause:** Stage 5 already requires browser_close, but execution went from DOM and Copy checks directly to opening the user-facing page. The validation session still contained the dashboard.

**Suggested fix:** Treat cleanup as a required result of every validation pass, including retries and post-commit checks. Track the owned browser session and close it in a finally block on success, failure or cancellation. Use browser_close for a dedicated session; in a shared browser close only the owned tab. Confirm the close result without launching another browser. Report cleanup failures. Leave the user's normal browser and live page untouched.
