---
class: principle
---

# Never bound a blocking command under an EOF-waiting capture

**Rule**

- The `perl -e 'alarm N; exec @ARGV'` bound kills only the exec'd process, never its descendants.
- Never run a bounded blocking command under a capture that waits for EOF (bats `run`, `$(...)`). Redirect to a file
  (`rc=0; cmd >"$out" 2>&1 || rc=$?`), then free any still-blocked FIFO reader by opening the FIFO for writing under a
  short alarm, and kill/wait background writers.
- Before rerunning a suite that timed out, kill its leftover processes; orphans contaminate repro counts.

**Why**

- bats `run` captures via `output="$(...)"` (bats-core `test_functions.bash`), which returns only when every holder of
  the capture pipe closes it.
- Verified repro (bats 1.14.0, macOS): `run perl -e 'alarm 2; exec @ARGV' bash -c 'x=$(cat "$fifo")' ...` with no
  writer → the alarm fires, but the command-substitution `cat`, blocked on the FIFO open, inherited the capture pipe
  via stderr and survives; the suite hung until an outer 12 s bound killed it. The same command redirected to a file
  passed its assertion, yet bats still hung at exit until the blocked reader was freed; with the release step the suite
  finished in ~3 s.
- Each hung run left the `bash`/`cat` pair alive as orphans, matching the reporter's contaminated repro counts.
- Corrects the earlier blocking-wait reference, which treated the alarm alone as a sufficient bound.

**Where** — `skills/workstyle-testing/SKILL.md` → Rules → "Bound every blocking wait in a test."
