---
class: principle
---

# Drive interactive-prompt tests through an emulated terminal

**Rule**

- Test an interactive CLI's prompts through a runner that emulates a terminal, not a bare pty byte relay
  (Python `pty.spawn`).
- The runner `pty.fork`s, sets `TIOCSWINSZ` in the child before exec, replies to the terminal queries the tool sends
  (`ESC ]11;?`, `ESC [6n`), types each answer only once its prompt string appears (long quiet timeout as fallback),
  and writes `\x04` after the last answer.
- Bound the runner with the portable blocking-wait bound (`perl -e 'alarm N; exec @ARGV'`), not GNU `timeout`.

**Why**

- Verified (Python 3, macOS): `pty.spawn(["sh","-c","stty size"])` prints `0 0`, so pagers treat every output as too
  long and consume the typed answers.
- Verified: `pty.spawn` over a piped stdin that runs out never delivers EOF to a child reading to end-of-input; the
  run hung until the alarm fired (rc 142).
- Verified: a `pty.fork` runner that sets `TIOCSWINSZ` (child reports `24 80`), answers on the prompt string, and
  writes `\x04` sees the child reach EOF and exit cleanly.
- Terminal-query mechanism (reporter's evidence, reproduced via raw `cat -v` output in the original session): the
  tool waits about a second for a reply; answers typed ahead are read as that reply, so later prompts get the wrong
  input.
- The reporter suggested GNU `timeout`; it is absent from stock macOS, so the fold points to the existing portable
  bound instead.

**Where** — `skills/workstyle-testing/SKILL.md` → Rules → "Drive an interactive CLI's prompts through an emulated
terminal, not a bare pty."
