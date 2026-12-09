---
skill: wk-sitrep
date: 2026-12-09
type: gap
severity: medium
verified-against-source: n/a
---

Page generation from a JSON spec works well, but three shell/jq traps cost reruns and a zone gap left carried times stale.

**What happened:** (1) A jq `reduce` bound the incremented counter with `(.n += 1) as $s | ... | .out += [...]`, so `.`
stayed the pre-increment state and every span got the same `data-t`; the unique-count assertion caught it. (2) A
carry-text patch used jq `sub()`, which treats its pattern as a regex, so a pattern containing `(` errored. (3) A zsh
loop used `set -- $r`, which does not word-split in zsh, so every per-PR `gh` row failed. (4) The prior page quoted times
in a different zone than the one the calendar now resolved to, so carried times (e.g. a 1:1 start) were an hour off
until patched.

**Root cause:** jq `as` bindings do not carry the update forward; `sub` is regex-only; zsh does not split unquoted
parameters; carried text embeds a zone the new run may not share.

**Suggested fix:** Document the generator idiom `.n += 1 | . as $s | ...`, a literal split/join substitution helper
for carry patches (abort when the target is missing), and `while read -r a b` over a heredoc for row loops. Add: build
the page from a JSON spec (carry map + prior info lines + one generator) so the Stage 7 write-back is a spec edit plus
regenerate; and when the resolved zone differs from the prior page's, convert every carried clock time and relabel the
zone in the section headers.
