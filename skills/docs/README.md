# wk-docs

Unified documentation, Markdown, and GitHub-safe Mermaid craft skill. Keeps
project documentation accurate after code changes, enforces claim-grounding and
Spec/RFC quality gates, applies 120-column Markdown hygiene and link
validation, and ensures every Mermaid diagram renders cleanly on GitHub.

**Version:** `2026.12.21-082123`

## Trigger

- `/wk-docs` — audit or update docs affected by code changes, or check
  Markdown/Mermaid quality
- Auto-invoked on code changes, new configurable surfaces, README/doc edits,
  spec/RFC/ADR authoring, source-to-artifact conversions (stories, slides,
  summaries), and Mermaid diagram authoring

## How It Works

```mermaid
flowchart TD
    A["Doc edit or code change"] --> B["Claim-grounding gate<br/>verify verbs and observations"]
    B --> C{"Doc type?"}
    C -->|Code sync| D["Update stale docs only<br/>sync docs/README.md"]
    C -->|Spec or RFC| E["Spec/RFC gate<br/>plus wk-arch-review"]
    C -->|Conversion| F["Transform faithfully<br/>item-by-item diff"]
    D --> G["Markdown hygiene<br/>120-col, headings, links"]
    E --> G
    F --> G
    G --> H["GitHub-safe Mermaid<br/>render-verify diagrams"]
```

## Core Rules & Gates

- **Claim-grounding gate:** every capability verb (`runs`, `validates`,
  `enforces`, `blocks`) must map to an implementing file or symbol; unimplemented
  claims are cut or downgraded. Conversions preserve source titles and intent
  with zero fabricated slots (`TBD` if unsourced). Failure claims record
  environment + symptom rather than universal `"is broken"`.
- **Mandatory doc updates & invariants:** new YAML fields, env vars, JSON
  fields, or CLI flags require user-facing doc updates in the same session.
  Enforced invariants are noted beside the enforced file with a pointer to the
  ADR.
- **No upstream bootstrapping:** never inject a `docs/` tree into upstream OSS
  repos or repos with an external docs layout; affected out-of-root docs
  (websites, CLI help, changelogs) are flagged for
  [`wk-workflow`](../workflow/README.md).
- **Spec / RFC quality gate:** enforces [`wk-arch-review`](../arch-review/README.md),
  YAML frontmatter, Diátaxis structure, multi-level diagrams, cross-section
  consistency sweeps, and no fabricated sizing.
- **Markdown craft:** 120-column prose wrap (never wrapping code, URLs, or
  unbreakable cells), single H1 with no skipped heading levels, whole-file
  read-through after batch edits, link validation before writing, and
  purposeful glyphs (never inside code, paths, or URLs).
- **GitHub-safe Mermaid:** `<br/>` line breaks (never `\n`), double-quoted
  labels with special characters, alphanumeric node IDs, `stateDiagram-v2`,
  absolute URLs only for `click` targets, and immediate browser render
  verification for every added or modified diagram.
