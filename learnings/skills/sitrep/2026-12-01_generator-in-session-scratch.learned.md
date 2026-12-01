---
skill: wk-sitrep
date: 2026-12-01
type: gap
severity: low
verified-against-source: n/a
---

An inline-only page generator is lost when its own assertion fails; keep it in the session scratch dir instead.

**What happened:** The page generator was a large inline heredoc. One of its own post-build assertions (no blank line in the body) was buggy: it counted the empty string after the final newline, so it aborted before writing. Because the script existed only in the command, the whole generator had to be re-sent to fix a one-line check. A second change later (Stage 7 write-back) needed another full re-send for the same reason.

**Root cause:** The skill says to generate spans inline with no script file, to honor the write-scope rule. That rule protects the sitrep repo and cwd; it does not forbid the harness's per-session scratch directory, which is outside both. Reading the rule as "never persist the generator anywhere" makes every retry and every Stage 7 write-back cost a full re-send.

**Suggested fix:** State that the generator may live in the session scratch directory (never the repo, cwd, or skills home) so a failed assertion or a write-back is a small edit plus a re-run. Add that assertions on the body must rstrip the trailing newline before splitting lines, and that a failed assertion must leave the live page untouched (write only after all checks pass).
