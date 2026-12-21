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
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# Docs, Markdown & Mermaid

Keep documentation grounded, accurate, scannable, and render-clean across every
`.md` file — code-change doc sync, READMEs, specs/RFCs/ADRs, conversions, and
Mermaid diagrams.

## Scope & File Access

- **HARD RULE (Docs-sync mode):** Write and Edit tools may ONLY target files
  under the project's docs root (`docs/`, `documentation/`, `doc/`, `site/` —
  whichever exists). Never write or edit files outside the docs root in
  docs-sync mode; Read, Glob, and Grep may access any path read-only.
- Update only docs made stale by the change; leave accurate docs alone. Flag
  affected out-of-root docs (website/docs-site source, CLI help, changelog) for
  the caller (`wk-workflow`) instead of editing them here.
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

- Scan all 5 canonical subdirs — **plans** (`docs/plans/`), **specs**
  (`docs/specs/`), **ADRs** (`docs/adr/`), **tutorials** (`docs/tutorials/`),
  and **examples** (`docs/examples/`):
  `find docs/ -name '*.md' 2>/dev/null | head -50`. Update only what changed.
- **New configurable surface → mandatory doc, unprompted.** New YAML config
  field, env var, JSON output field, or CLI flag → update user-facing docs in
  the same session. New config-schema section → add a `docs/specs/` entry
  (context, decision, data flow, config reference).
- **Record invariants at their point of enforcement, not only in an ADR.** A
  decision constraining a list, config key, or build input → place a short
  invariant note + ADR pointer beside the enforced file (or agent-instructions
  file); let the ADR hold rationale without duplicating it. The note **adds to
  the ADR, never replaces it**.
- **Never bootstrap upstream OSS.** Public repos owned by neither the user nor
  `$GITHUB_ORG` (or repos with an external docs layout) → follow their layout;
  never inject an unrequested `docs/` tree.
- Owned repo lacking `docs/` → bootstrap structure and keep `docs/README.md`
  synced whenever docs are added or removed:

  ```bash
  mkdir -p docs/{plans,specs,adr,tutorials,examples}
  ```

  ```markdown
  # Documentation

  | Section | Description |
  |---------|-------------|
  | [Plans](plans/) | Implementation plans |
  | [Specs](specs/) | Design specifications |
  | [ADR](adr/) | Architecture decision records |
  | [Tutorials](tutorials/) | Step-by-step guides |
  | [Examples](examples/) | Example configurations |
  ```

## Spec / RFC Quality Gate

Applies to **specs, RFCs, design docs, ADRs, and plans**:

- **HARD RULE — Mandatory arch review:** per `wk-arch-review`'s contract, run
  it once on the finished draft before delivery. Read its record when one
  covers this artifact; otherwise the authoring gate dispatches it. **Never
  deliver an arch-bearing doc with no recorded verdict.**
- **YAML frontmatter:** `title`, `type` (`RFC | spec | ADR | plan`), `status`,
  `author`, `created`, `last_updated`, `epic` (ticket URL), `reviewers`,
  `labels`, `related` (`{title, path-or-url}`).
- **Diátaxis structure:** separate explanation (why — motivation, context,
  goals), reference (what — interfaces, schemas), and guide (how — worked
  examples); open with a brief **"How to read this doc"** note naming the
  sections and what each reader type focuses on.
- **Multi-level diagrams:** open the guide with ONE overview interaction
  diagram, then one focused detail diagram per component (never one monolith).
- **Link hygiene:** resolve every referenced doc path on disk and verify every
  ticket and URL before writing; mark unwritten artifacts `TBD` explicitly —
  never leave a dead or speculative link unmarked.
- **No fabricated sizing:** omit effort/timeline estimates, or mark `TBD`,
  unless user-supplied.
- **Cross-section consistency:** after editing a concept, grep the whole doc
  for its core terms and reconcile tense, qualifiers, and status across
  narrative, tables, and summaries.
  - **Reversing a verdict → sweep by the subject's identifier, not the
    retracted wording.** Every phrase the old verdict justified is in scope:
    **acceptance criteria, summary tables, and downstream config** the doc
    drove.

## Markdown Craft

- **120-column prose wrap:** hard-wrap prose lines at ≤ 120 columns. Never wrap
  code blocks, inline code, URLs, or unbreakable table cells. Check with:
  `awk 'length > 120 {print NR": "length": "$0}' <file>`.
- **Heading hierarchy:**
  - **Artifact templates override this hierarchy:** when another active skill
    prescribes an exact Markdown shape, preserve it — including a **deliberate
    absence of H1**; apply generic rules only where the template is silent.
  - Single H1 (document title), H2 major sections, H3 subsections, H4 callouts,
    **never skip heading levels**.
  - **Avoid H5/H6** — if content needs that depth, **restructure into
    sub-documents**.
- **HARD RULE — Structure read-through:** after any batch edit that adds or
  moves content, read the entire file top to bottom. Verify every item fits its
  heading, heading style is uniform, nothing is duplicated, and voice and
  **pronouns match**. Treat "is it formatted correctly?" as **structure +
  syntax, never syntax alone**.
- **HARD RULE — Validate all links before writing:** external URLs return
  2xx/3xx; relative paths exist on disk; `#anchor` links match existing GFM
  headings (**lowercase, spaces → `-`, punctuation stripped**); mark unwritten
  artifacts `TBD` explicitly. Validate with:

  ```bash
  grep -oE '\[([^\]]+)\]\(([^)]+)\)' <file> | grep -oE '\(([^)]+)\)' | tr -d '()' | while read -r url; do
    case "$url" in
      http*) curl -sI --max-time 10 --location "$url" 2>&1 | grep -E '^HTTP' | tail -1 ;;
      \#*)   echo "anchor: $url (verify heading exists)" ;;
      *)     stat "$(dirname <file>)/$url" 2>/dev/null && echo "ok: $url" || echo "MISSING: $url" ;;
    esac
  done
  ```

- **Purposeful glyphs:** pick one thematic emoji per category and stay
  consistent in headings and admonition blockquotes (`> ⚠️ **Warning:**`,
  `> 💡 **Tip:**`, `> 📌 **Note:**`). **Never** place emojis inside inline
  code, paths, CLI commands, or URLs.
  - **Canonical 13-emoji palette:** 🚀 deployment/release · 🔒 security/auth ·
    📦 packages/dependencies · ⚙️ configuration · 🧪 testing · 📝 documentation
    · ⚠️ warning/caution · ✅ success/done · ❌ failure/error · ⚡ performance
    · 🗄️ database · 🔌 API · 🏗️ architecture/structure.

## GitHub-Safe Mermaid

- **HARD RULE — Diagram relational content:** use Mermaid for any relational,
  hierarchical, sequential, or flow content. Never substitute **ASCII art,
  plain lists**, or prose tables for structure that a diagram makes scannable.
  Exceptions: **changelogs, glossaries**, or content with no structural
  relationships.
- **Audit mode:** manual `/wk-mermaid` audits all `mermaid` blocks in the
  current file/repo against these rules.
- **Supported diagram types** (always tag the fence `mermaid`; use
  `stateDiagram-v2`, never legacy `stateDiagram`):

  | Content | Type |
  |---------|------|
  | System flow, pipeline, decision tree | `flowchart TD` / `flowchart LR` |
  | Request/response, API interaction | `sequenceDiagram` |
  | Type hierarchy, class relationships | `classDiagram` |
  | State machine, lifecycle | `stateDiagram-v2` |
  | Entity relationships | `erDiagram` |

- **HARD RULE — Line breaks use `<br/>`, never `\n`.** Literal `\n` renders as
  visible `\n` on GitHub. Example:
  `A["Resolve base branch"] --> B["Write .cleared.json<br/>Hand back to caller"]`.
- **Quote labels with special chars:** wrap labels containing `() {} [] # : ;
  < > & |` or quotes in double quotes (e.g., `A["fetch(resource) → JSON"]`).
  Quote or remove `|` inside edge labels. Keep node **IDs** alphanumeric (`A`,
  `step1`) and put all human text in the bracketed label, never the ID.
- **HARD RULE — `click` targets MUST be absolute URLs.** `click X call <fn>` is
  stripped; relative/anchor `click` targets (`./`, `../`, `#`) resolve against
  GitHub's sandboxed iframe and 404. Prefer markdown links beside the diagram
  or full `https://` URLs. No raw HTML beyond `<br/>`; keep `%%{init}%%`
  minimal.
- **HARD RULE — Render-verify every changed diagram immediately.**
  - Grep first:
    `grep -nE '\\n|^[[:space:]]*click[[:space:]]+[^"]*"(\./|\.\./|#)' <file>`
    must return nothing (catches `\n` and relative `click`, but misses
    structural errors like malformed `opt`/`alt`/`loop`/`par` or unclosed
    subgraphs).
  - Render every added/modified diagram in a browser (Antigravity browser
    subagent, Chrome DevTools MCP, or GitHub preview) in the same pass before
    committing — confirm **no Mermaid syntax error box and nodes show line
    breaks, not literal `\n`**. Never defer or let one green diagram vouch for
    another; **URL generation is not validation — the browser open is**.
- **Bulk-fix safety:** when fixing existing diagrams across many files, **sweep
  mermaid-fenced lines only — never replace `\n` in surrounding prose**.
