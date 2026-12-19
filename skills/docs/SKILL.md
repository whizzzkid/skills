---
name: wk-docs
description: >-
  Unified documentation, Markdown, and GitHub-safe Mermaid craft skill. Keeps
  docs accurate after code changes, enforces claim-grounding and Spec/RFC
  gates, 120-col Markdown hygiene, link validation, and render-verified
  Mermaid diagrams.
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# Docs, Markdown & Mermaid

Keep documentation grounded, accurate, scannable, and render-clean across every
`.md` file — code-change doc sync, READMEs, specs/RFCs/ADRs, conversions, and
Mermaid diagrams.

## Scope & File Access

- **Docs-sync mode:** detect docs root (`docs/`, `documentation/`, `doc/`,
  `site/`). Update only docs made stale by the change; leave accurate docs
  alone. Flag affected out-of-root docs (website source, CLI help, changelog)
  for the caller (`wk-workflow`).
- **Markdown & Mermaid rules** apply to every `.md` file created or edited.

## Claim-Grounding Gate

Applies to every doc, README, announcement, PR body, and conversion.

- **HARD RULE — Ground capability verbs, not just figures.** Extract every
  capability verb (`runs`, `executes`, `validates`, `enforces`, `blocks`,
  `prevents`, `detects`, `learns`, `remembers`) and verify the implementing
  file or symbol. Unimplemented → downgrade to roadmap language or cut. Audit
  title, subtitle, and one-line summary first.
- **HARD RULE — Conversion is a transform, not a rewrite** (regenerating from a
  source, or turning an inventory/spec/notes into stories, slides, or summary):
  - Source wording is authoritative: preserve item titles and intent;
    elaborations are supporting detail, never replacements.
  - Add no claim absent from source. Leave unsourced template slots (owner,
    baseline, date) omitted or `TBD`.
  - Compare artifact to source item by item (count, order, sub-items, owners,
    wording) before finishing and name every intentional difference.
- **HARD RULE — Failure claims are observations, not properties.** Write
  `"fails on <env> with <symptom>; unverified elsewhere"`, never universal
  `"is broken"`. Require a second environment to agree before declarative voice
  or config changes (disabling gates, relaxing acceptance criteria).

## Doc Sync & Bootstrap

- Scan existing docs (`find docs/ -name '*.md' 2>/dev/null | head -50`); update
  only what changed.
- **New configurable surface → mandatory doc, unprompted.** New YAML config
  field, env var, JSON output field, or CLI flag → update user-facing docs in
  the same session. New config-schema section → add a `docs/specs/` entry
  (context, decision, data flow, config reference).
- **Record invariants at their point of enforcement, not only in an ADR.** A
  decision constraining a list, config key, or build input → place a short
  invariant note + ADR pointer beside the enforced file (or agent-instructions
  file); let the ADR hold rationale without duplicating it.
- **Never bootstrap upstream OSS.** Public repos owned by neither the user nor
  `$GITHUB_ORG` (or repos with an external docs layout) → follow their layout;
  never inject an unrequested `docs/` tree.
- Owned repo lacking `docs/` → bootstrap
  `docs/{plans,specs,adr,tutorials,examples}` + `docs/README.md` index; keep
  `docs/README.md` synced when adding or removing docs.

## Spec / RFC Quality Gate

Applies to **specs, RFCs, design docs, ADRs, and plans**:

- **Mandatory arch review:** run `wk-arch-review` once on the finished draft
  before delivery.
- **YAML frontmatter:** `title`, `type` (`RFC | spec | ADR | plan`), `status`,
  `author`, `created`, `last_updated`, `reviewers`, `labels`, `related`
  (`{title, path-or-url}`).
- **Diátaxis structure:** separate explanation (why), reference (what), and
  guide (how); open with a brief "How to read this doc" note.
- **Multi-level diagrams:** open guide with ONE overview interaction diagram,
  then one focused detail diagram per component (never one monolith).
- **No fabricated sizing:** omit effort/timeline estimates, or mark `TBD`,
  unless user-supplied.
- **Cross-section consistency:** after editing a concept, grep the whole doc
  for its core terms and reconcile tense, qualifiers, and status across
  narrative, tables, and summaries. Reversing a verdict → sweep by subject
  identifier, not retracted wording.

## Markdown Craft

- **120-column prose wrap:** hard-wrap prose lines at ≤ 120 columns. Never wrap
  code blocks, inline code, URLs, or unbreakable table cells. Check with:
  `awk 'length > 120 {print NR": "length": "$0}' <file>`.
- **Heading hierarchy:** single H1 (document title; respect template overrides),
  H2 major sections, H3 subsections, H4 callouts, avoid H5/H6, **never skip
  heading levels**.
- **HARD RULE — Whole-file read-through:** after any batch edit that adds or
  moves content, read the entire file top to bottom. Verify every item fits its
  heading, heading style is uniform, nothing is duplicated, and voice matches.
- **HARD RULE — Validate all links before writing:** external URLs return
  2xx/3xx; relative paths exist on disk; `#anchor` links match existing GFM
  headings; mark unwritten artifacts `TBD` explicitly.
- **Purposeful glyphs:** consistent thematic emojis in headings and admonition
  blockquotes (`> ⚠️ **Warning:**`, `> 💡 **Tip:**`, `> 📌 **Note:**`).
  **Never** place emojis inside inline code, paths, CLI commands, or URLs.

## GitHub-Safe Mermaid

Use Mermaid (never ASCII art or prose tables) for relational, hierarchical,
sequential, or flow content. Enforce on every ` ```mermaid ` block:

- **Supported types:** `flowchart TD`/`LR`, `sequenceDiagram`, `classDiagram`,
  `stateDiagram-v2` (never legacy `stateDiagram`), `erDiagram`. Always tag the
  fence `mermaid`.
- **HARD RULE — Line breaks use `<br/>`, never `\n`.** Literal `\n` renders as
  visible `\n` on GitHub.
- **Quote labels with special chars:** wrap labels containing `() {} [] # : ;
  < > & |` or quotes in double quotes (`A["fetch(x) → JSON"]`). Avoid unquoted
  `|` in edge labels. Keep node IDs alphanumeric (`A`, `step1`).
- **HARD RULE — `click` targets MUST be absolute URLs.** `click X call <fn>` is
  stripped; relative/anchor `click` targets (`./`, `../`, `#`) resolve against
  GitHub's sandboxed iframe and 404. Prefer markdown links beside the diagram
  or full `https://` URLs. No raw HTML beyond `<br/>`; keep `%%{init}%%`
  minimal.
- **HARD RULE — Render-verify every changed diagram immediately.** Grep
  (`grep -nE '\\n|^[[:space:]]*click[[:space:]]+[^"]*"(\./|\.\./|#)' <file>`)
  misses structural syntax errors (`opt`/`alt`/`loop`/`par`, unclosed
  subgraphs). Render every added/modified diagram in a browser (Antigravity
  browser subagent, Chrome DevTools MCP, or GitHub preview) in the same pass
  before committing — never defer or let one green diagram vouch for another.
