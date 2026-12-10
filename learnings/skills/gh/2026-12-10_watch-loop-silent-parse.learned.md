---
skill: wk-gh
date: 2026-12-10
type: correction
severity: medium
verified-against-source: yes
---

A background CI watch whose `--jq` failed to parse spun silently until its time limit.

**What happened:** A `gh pr view --jq` filter with escaped quotes inside `bash -c '...'` raised a jq syntax error on
every poll. The loop's `case` treated the error text as "not terminal" and slept, so the watch ran out its time limit
while CI had long since gone green.

**Root cause:** The loop did not check `gh`'s own exit status or the shape of the output before branching. The error
text fell through to the default "keep waiting" arm. This is the same class of bug the Buildkite watch rule covers;
the `gh` watch path had no equivalent rule.

**Suggested fix:**
- In any `gh` polling loop, capture output with `out=$(gh ...) || exit 2` and exit non-zero on empty output.
- Make the default `case` arm anchor on the expected SHA prefix, so unexpected text never reads as "still running".
- Print the first poll and check it before relying on the watch.
