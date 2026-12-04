---
skill: wk-workstyle-testing
date: 2026-12-04
type: gap
severity: medium
verified-against-source: yes
---

To test an interactive CLI's prompts, emulate a terminal; don't just give it a pty.

**What happened:** Prompt tests driven through Python's `pty.spawn` hung or answered the wrong prompt, for three separate reasons:
1. The window size defaulted to 0x0, so pagers (`less`, delta) treated every diff as too long and swallowed the answers.
2. The tool under test sent terminal queries (`ESC ]11;?` for the background colour, `ESC [6n` for the cursor position) and waited about a second for a reply that never came. Answers typed ahead got read as the reply.
3. Once stdin ran out, the child never saw end-of-file, so a prompt still waiting blocked forever.

**Root cause:** `pty.spawn` only relays bytes. A real terminal also sets a window size, answers queries, and turns Ctrl-D into end-of-file. I confirmed each cause by reproducing it outside bats with a time limit and reading the raw output with `cat -v`.

**Suggested fix:** Use a small runner instead. It should `pty.fork`, set `TIOCSWINSZ` in the child before exec, reply to known queries, type each answer only when a prompt string appears (with a long quiet timeout as a fallback), and send `\x04` after the last answer. Always run prompt tests under `timeout` so a hang fails fast instead of stalling the suite.
