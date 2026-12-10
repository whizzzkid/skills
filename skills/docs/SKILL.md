---
name: wk-docs
description: >-
  Check for and update documentation affected by code changes. Use when making
  code changes, adding features, modifying APIs, or when docs may be stale.
  Bootstraps a docs structure if the project doesn't have one. Also use when
  converting a source document (inventory, spec, notes) into stories, slides,
  or a summary.
allowed-tools:
  - "Bash(find docs/:*)"
  - "Bash(mkdir docs/:*)"
  - Read
  - Glob
  - Grep
  - Write
  - Edit
  - AskUserQuestion
model: sonnet
effort: low
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: "2026.12.10-091449"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-1.5
---

# Docs

Update docs affected by code changes; bootstrap a docs structure when none exists.

## File Access Rules

**HARD RULE:** Write and Edit tools may ONLY target files under the project's docs root (check for `docs/`,
`documentation/`, `doc/`, or `site/` — use whichever exists). Never write or edit files outside the docs root.
Read, Glob, and Grep may access any path (read-only).

## Claim-Grounding Gate

Apply to every doc, README, announcement, PR-body accuracy pass, and source-to-artifact conversion — not only
Step 4 artifacts.

**HARD RULE — ground capability verbs, not just figures.** A pass scoped to citable numbers ships false
capability claims untouched: a claim with no number is never examined.

- Extract every **capability verb** (runs, executes, validates, enforces, blocks, prevents, detects, learns,
  remembers); require each to name the file or symbol implementing it. No implementing code path → downgrade
  to roadmap language or cut it.
- Audit title, subtitle, and one-line summary first: they compress hardest and are least likely to carry a
  citation.
- **Important — a conversion is a transform, not a rewrite.** Covers regenerating from a source file and turning
  an inventory, spec, or notes into stories, slides, or a summary.
  - The source wording is authoritative: keep each item's title and intent. The user's elaborations and research
    become supporting detail, never a replacement (a broader spoken answer silently renames the item).
  - Add no claim absent from the source. Fill no template slot (owner, baseline, date) without one → omit it or
    write `TBD`.
  - Before reporting done, compare the artifact to the source item by item — count, order, sub-items, owners,
    wording — and name every intentional difference to the user. (Drift is invisible from inside the artifact; a
    sub-item folded into its parent only shows side by side.)
- **A failure claim is an observation, not a property — record where it was seen.** Write "fails on `<env>`
  with `<symptom>`; unverified elsewhere", never the universal "is broken". Require a second environment to
  agree before the claim earns declarative voice or drives config (excluding a check from required gates,
  relaxing acceptance criteria).

## Step 1: Check for Affected Docs

Scan plans (`docs/plans/`), specs (`docs/specs/`), ADRs (`docs/adr/`), tutorials (`docs/tutorials/`), and
examples (`docs/examples/`):

```bash
find docs/ -name '*.md' 2>/dev/null | head -50
```

Update only docs the changes made inaccurate — leave correct docs alone.

- **New configurable surface → mandatory doc, unprompted.** A new YAML config field, env var, JSON output
  field, or CLI flag → write or update the user-facing doc (README, repository guide) in the same session; do
  not wait for the user to ask. New config-schema section → also add a `docs/specs/` entry (context, decision,
  data flow, config reference) per Step 4's quality gate.
- **Record an invariant at its point of enforcement, not only in an ADR.** A decision constraining a specific
  list, config key, or build input → state it as a short note beside that thing (in the file an agent edits to
  violate it, or the repo's agent-instructions file); let the ADR carry the reasoning. Keep the note to the
  invariant plus an ADR pointer — never duplicate the rationale. The note adds to the ADR, never replaces it.

- **Website and changelog count as affected docs.** A website/docs-site source outside the docs root
  (`website/`, `docs-site/`, a mkdocs/Docusaurus/Hugo config), CLI help, or a changelog the change makes
  inaccurate → list it for the caller to edit (`wk-workflow` Phase 7); never write it from here (File Access
  Rules).

## Step 2: Bootstrap if Missing

**Never bootstrap someone else's project.** Upstream OSS repo (public, owner neither the user nor
`$GITHUB_ORG`) or a repo whose docs live elsewhere (website source, README-only by choice) → skip this step and
follow its layout (an unrequested docs tree is noise for the maintainer).

No `docs/` folder → create one with a minimal `docs/README.md` index:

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

## Step 3: Keep Index Current

`docs/README.md` exists → update its index when adding or removing docs: list every doc, leave no stale entry.

## Step 4: Spec / RFC Quality Gate

Apply ONLY when authoring or finalizing a **spec, RFC, design doc, ADR, or plan** — routine README/code-doc
updates use Steps 1-3. Enforce every gate before writing or delivering:

- **Arch review is mandatory on this class of doc**, per [`wk-arch-review`](../arch-review/README.md)'s
  contract: run it once on the finished draft, before delivery. Read its record when one covers this artifact;
  otherwise the authoring gate (this step, or `wk-plan` when the plan owns the doc) dispatches it. Never deliver
  an arch-bearing doc with no recorded verdict.
- **Frontmatter (machine-readable YAML):** `title`, `type` (RFC | spec | ADR | plan), `status`, `author`,
  `created`, `last_updated`, `epic` (ticket URL), `reviewers` (list), `labels`, `related` (list of
  `{title, path-or-url}`).
- **Diátaxis structure:** separate explanation (why — motivation, context, goals) from reference (what —
  interfaces, schemas) from guide (how — worked examples). Lead with a "How to read this doc" note naming the
  sections and what each reader type focuses on.
- **Diagram discipline:** open the guide section with ONE block/interaction diagram of all major components
  and their contracts, then one focused detail diagram per major component in its own section. Never ship a
  single monolithic diagram.
- **Link hygiene:** resolve every referenced doc path on disk and verify every ticket/URL before writing. Mark
  any reference to a not-yet-created artifact `TBD` explicitly — never leave a dead or speculative link
  unmarked.
- **No fabricated sizing:** omit effort/timeline estimates, or mark them `TBD`, unless the user supplied them.
- **Important — cross-section consistency:** after editing any concept, grep the whole doc for its core terms
  and review every hit for consistent tense, qualifier, and implementation status (a risk-table row or summary
  stating the old default is a top bot-review flag).
  - **Reversing a verdict → sweep by the subject's identifier, not the retracted wording.** Every phrase the
    old verdict justified is in scope — acceptance criteria, summary tables, downstream config the doc drove.

## Post-Completion

Invoke `wk-learn docs`.
