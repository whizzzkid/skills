# Rendering Contract

## SilverBullet integration

- Invoke [`wk-silverbullet`](../../silverbullet/README.md) for layout mechanics. It
  owns HTML-block blank-line rules, span-checkbox pattern, onclick handler,
  `window.client` API, `space-style` CSS, force-reload. This skill owns content
  selection.
- SilverBullet parses inline hashtags in link text → escape every `#` as `\#`,
  use full PR/issue titles (`repo\#N: commit-style title`), omit items with no
  canonical URL.
- A patch to an existing line must keep every `\#`: `sed`/`awk` replacement
  strings consume the backslash and silently revert the escape, so replace via
  shell parameter substitution and compare the `\#` count before and after.
- Never emit HTML entities (`&lt;`, `&gt;`, `&amp;`) in span text — SilverBullet renders them literally. Replace
  angle brackets in titles with a plain separator glyph (`—`, `/`).

## Layout structure

- `live.md` is an HTML flexbox 3-column layout, not a Markdown table. Both
  `start` and `end` write frontmatter + `# Live — {DATE}` + one
  `<div class="sitrep-row">` containing three `<div class="sitrep-col">`.
- Actionable items use `<span class="st-item">` with a nested
  `<span class="st-cb" data-t="tN" data-done="false" onclick="HANDLER">`.
- The three columns are siblings: each `sitrep-col` closes before the next
  opens, all direct children of `sitrep-row`. Containment checks cannot detect
  a column nested inside another — the render gate asserts parentage and
  distinct, increasing left edges.
- `data-t` is unique and sequential per page (`t1`…`tN`).
- `start` columns: **col1** Calendar + Slack + Email; **col2** Needs attention now (first) + ASAP + GitHub Inbox +
  Auto-Actions + Jira; **col3** Meta + Standup + This Week + Notes + Backlog.
- `end` columns: **col1** prep; **col2** carry-forward + follow-ups + DX; **col3** notes.
- `live.md` frontmatter: `date`, `employer`, `generated_with`, `generated_at` (`end` adds `end_completed_at:`).
- Auto-action items already done at generation start `data-done="true"`; nested
  sub-items use `class="st-item st-nested"`.

## Terminal state rule

**Mark done only what is terminal.** An auto-action leaving an artifact the
user must still act on (unsubmitted draft, unsent reply) renders its launch
done but stays open work — re-query and re-surface it every run until the
artifact is terminal. A draft whose PR merged or closed is moot — drop it, never list it.
The same holds for any artifact the user owes on an external system (scorecard, feedback
form): only its submitted state is done; a saved `draft` renders as still owed.

## Nesting constraints

Group items only via the flat `st-item`/`st-nested` span pattern already in the
file. **Never freelance a new tag or nesting shape**; only a documented classed
`<div>` (the standup copy block) may nest inside `.sitrep-col`, and never with a
blank line before or after it — a blank line anywhere in a column body ends that
column's HTML block and ejects the rest full-width below the row, at any nesting
depth.

Link lists of actionable items (e.g. the GitHub Inbox) use one `<span class="st-item st-nested">` per link, each
with its own `st-cb` checkbox and `data-t`, exactly like any other actionable item. A checkbox-less bullet is only for
non-actionable text. Escape `[` and `]` inside link text.

## Non-actionable content

- Inside a column, each non-actionable line (meeting, FYI, sub-heading) is a
  checkbox-less `<span class="st-item st-info">`; the render gate exempts
  `st-info` from its checkbox assertion.
- Only a section's `**bold**` header line and the documented standup copy
  block stay outside spans. Never write raw text or `<br>`-terminated lines in
  a column — that shape nested later columns inside the first.

## Priority/urgency sorting

Sort by priority/severity, staleness, due date, then undated. Lead with 🔴
overdue/ASAP, 🟡 due ≤3 days, or 🟢 later/no hard date; append `⏳ {N}d`
after 7 days pending. Format due dates as `**📅 YYYY-MM-DD**`.

- **Exactly one leading urgency glyph.** On carry-over, strip every leading `🔴`/`🟡`/`🟢` before prefixing the
  recomputed one (re-prefixing a carried line stacks glyphs run over run).

## Patching an existing page

Relocated from `SKILL.md` Stage 4 to hold the body under its size ceiling. Each rule's headline and every pre-write
assertion stay inline; this section carries the full recipe and the failure each step prevents.

- **Mostly carry-over → transform the prior page, don't regenerate.** Edit it in place keyed by `data-t` (drop,
  replace, append, insert; new spans from the generator), then renumber from `t1` and assert uniqueness. Carried
  handler bytes must equal the canonical recipe, else regenerate that span (a drifted page propagates its drift).
  - **Resolve every target index before the first edit.** Build an `{old data-t: line index}` map up front, set
    drops to a sentinel, apply inserts from the highest index down, filter sentinels, then renumber (a replaced
    span loses its old `data-t`; any insert or delete shifts every later index).
  - **After a rollover close, transform the pre-close page.** Save it (or read it from the commit before the close)
    as generator input; keep the close commit separate. Every insertion anchor matches exactly one line — assert
    count == 1 before writing. (The close adds lines, shifting every index; a shared substring anchor duplicates.)
- **One generator, named fields.** `start` Stage 4, `end` Stage 5, and every post-commit patch reuse one generator;
  never a second helper — hand-typed handlers and IDs drift; a positional helper put item text in `data-done`; a
  literal `<word>` parses as a tag and nests every column inside the first.
- **jq generator traps.** Thread state through `.`: `.n += 1 | . as $s | .out += [... $s.n ...]`; the form
  `(.n += 1) as $s | .out += [...]` binds the incremented copy to `$s` but leaves `.` at the old counter, so every
  span gets the same `data-t` (the uniqueness assertion catches it). A literal text swap inside jq is
  `split($old) | join($new)`, guarded by `index($old) != null` (abort on a miss); `sub`/`gsub` read the pattern as a
  regex, so an unbalanced `(` errors and `.`/`*` match more than intended. Verified on jq 1.8.
- **Row loops over generator output.** Use `while read -r a b`, never zsh `set -- $r` (zsh does not word-split an
  unquoted parameter, so every field lands in `$1`; [`wk-workstyle-shell`](../../workstyle-shell/README.md)).
- **Line checks strip the final newline first.** Build the page in a variable, run every assertion, write only on
  all-pass; split lines after removing the trailing newline (its empty tail reads as a blank line, aborting a valid
  page).
- **Patch lines without eating `\#`.** Replace a line in place via shell parameter substitution, never a
  `sed`/`awk` replacement (both strip the `\` from `\#`); `\#` count before = after, else re-patch. Assert each
  substitution's target exists before writing; abort on a miss (a missed target is a silent no-op).
- **Multi-line patch → newline in a variable.** Assign `nl=$'\n'` first and substitute `$nl`; an inline `$'\n'`
  stays literal inside a double-quoted substitution under zsh. After any patch, grep for stray literal `\n` text
  outside the copy-block line, and assert every `data-t="t` attribute is unique and alone on its line (canonical
  markup emits bare `'data-t='` and `join('\n')`; a check matching those fails valid pages).

## Style

Keep CSS/Lua in `$EMPLOYER/sitrep-style.md`; never regenerate it daily. After
style edits, force reload and verify before finishing.
