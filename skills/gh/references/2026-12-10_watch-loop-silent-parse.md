---
class: principle
source: learnings/skills/gh/2026-12-10_watch-loop-silent-parse.learned.md
date: 2026-12-10
skill: wk-gh
---

**Rule** — A hand-rolled background `gh` poll captures `gh` alone and exits non-zero on its failure or on empty
output. Its keep-waiting `case` arm names only the expected non-terminal values (anchored on the expected head SHA
prefix when the output carries it); the default arm prints the value and exits non-zero. Under `bash -c '...'`, pass
the `--jq` filter as a positional argument; print the first poll and read it before trusting the watch.

**Why** — A `--jq` filter with escaped quotes inside `bash -c '...'` raised a jq syntax error on every poll. The loop
never checked `gh`'s exit status, and its `case` sent the error text to the catch-all "keep waiting" arm, so the watch
ran out its time limit while CI had gone green. The retry-loop rule (gate on `gh`'s own status) was scoped to
retries, and the parse-proof rule lived only in the Buildkite skill, so the `gh` watch path had no rule.

**Where** — `SKILL.md` → *CI Status and Merge Readiness*, hand-rolled poll bullet; README Noteworthy.
