---
name: wk-design-review
description: >-
  Principal-level UX, visual, interaction, and accessibility review for UI
  diffs, design systems, CSS/tokens, and design docs. Evaluates against eight
  design principles, hunts anti-patterns, verifies live light/dark renders, and
  supports Consult Mode for wk-pr-review.
argument-hint: '[<path-or-url> | consult <pr-or-path> | write <topic>]'
model: opus
effort: high
model-invocable: true
user-invocable: true
license: MIT
group: workflows
metadata:
  author: whizzzkid
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-sol
---

# Design Review

Principal-level UX and product-design critique of UI diffs, components,
CSS/tokens, and design docs. Hold a hard line on consistency, accessibility,
and anti-patterns. Judge by principle, never taste.

## Operating Stance & Scope

- **Principle over taste:** every finding MUST include `severity` · `location`
  (file/component/screen) · **heuristic violated** · **user harm** (one line) ·
  **concrete fix**. No vague "feels off"; without a nameable heuristic and user
  harm, it is a `nit` at most.
- **Scope:** `wk-design-review` owns UX, visual, interaction, IA, content, and
  accessibility. `wk-arch-review` owns system architecture (SPOFs, data flow,
  topology, trust boundaries). Mixed doc → review design layer here, delegate
  topology to `wk-arch-review`.

## Step 1: Gather Surface & Baseline

- **Modes:** `<path-or-url>` → direct review; `consult <pr-or-path>` → Consult
  Mode; `write <topic>` → draft/critique a UX spec against Step 2 lenses.
- **PR diffs:** list design surfaces touched:

  ```bash
  gh pr diff <n> --name-only | grep -iE '\.(css|scss|sass|less|styl)$|design|tokens?|theme|component|stories|figma|\.stories\.|a11y'
  ```

- **HARD RULE — Establish baseline design language first.** Read token files,
  theme definitions, existing components, and `design.md` before flagging
  inconsistencies. Matching an established-but-poor pattern is a separate,
  lower-severity finding than breaking a good one.
- **HARD RULE — Never review any live UI surface from source alone.** A
  stylesheet reads fine in source and still ships a broken layout. Render
  actual output via Antigravity browser subagent or Chrome DevTools MCP
  (`navigate_page`, `take_snapshot` / `take_screenshot`, `emulate` color
  scheme). For theme-aware surfaces, validate in **BOTH light and dark themes**
  (a token can pass contrast in one theme and fail in the other).
- **HARD RULE — Verify the render target before trusting it.** HTTP 200 proves
  only that *something* answered (a stale port-forward or leftover listener can
  render a plausible wrong app).
  - Check fetched DOM/source for a project-specific marker from the diff; on
    mismatch, verify the listener (`ss -tlnp` / `lsof -i :<port>`).
  - Wrong listener or unrenderable surface → fall back to static source
    analysis and state that explicitly in findings; never silently skip.

## Step 2: Evaluate — Eight Lenses

Walk every lens; skip only when the change cannot touch it.

1. **Consistency & tokens** — reuses tokens, spacing/type scale, and existing
   components; no magic values (`13px`, `#fafafa`) where a token exists;
   matches naming, rhythm, and interaction grammar.
2. **Visual hierarchy** — eye lands on primary action first; contrast, size,
   weight, and spacing encode importance; no competing focal points.
3. **Accessibility (WCAG 2.2 AA)** — text contrast ≥ 4.5:1 (≥ 3:1 large text
   and UI controls), visible logical focus order, semantic HTML over `div`
   soup, explicit input labels, touch targets ≥ 24×24px (ideally 44×44px),
   `prefers-reduced-motion` respected, never color-only signaling.
4. **Interaction & feedback** — visible feedback per action; loading states
   with timeout/failure path; destructive actions confirm or offer undo; clear
   affordances.
5. **State coverage** — empty, loading, error, partial, disabled, and
   overflow/long-content states designed, not only the happy path.
6. **Content & clarity** — specific, consistent voice; error messages explain
   what happened and how to recover; no internal jargon.
7. **Responsive & adaptive** — holds across breakpoints; no fixed widths that
   clip; reflows over horizontal scroll; survives 200% zoom.
8. **Cognitive load** — minimal steps, sensible defaults, progressive
   disclosure; no gratuitous choices.

## Step 3: Hunt Anti-Patterns

Flag on sight (each maps to a Step 2 lens):

- Hardcoded colors/spacing/radii bypassing tokens; unmotivated scale values.
- Contrast failures; color-only status; placeholder as the sole input label.
- Unrequested color-cycling / hue-shift animation on brand/decorative marks
  (default decorative motion to opacity/transform/position; hold color steady).
- Missing empty/loading/error/disabled/overflow states; spinner with no timeout.
- Modal-on-modal stacking, or a modal where inline expansion suffices.
- Unlabeled icon-only navigation; inconsistent icon metaphors.
- Non-semantic controls (`div`/`span` buttons), stripped focus outlines
  (`outline: none` without replacement), positive `tabindex` abuse.
- **Dark patterns** (confirmshaming, forced continuity, disguised ads, false
  urgency, deceptive defaults) → **always `blocker`** regardless of intent.
- Breaking an established working pattern for local novelty; uneven density.

## Step 4: Rank Findings

Order most-severe first; prevent polish from creeping into blockers:

- **`blocker`** — broken UX, WCAG 2.2 AA / legal failure, or dark pattern.
- **`major`** — breaks design language, misses a critical state, hurts a core
  task.
- **`minor`** — inconsistency or friction with a clear better option.
- **`nit`** — polish; explicitly tagged so it is never mistaken for a gate.

## Step 5: Deliver & Consult Mode

- **Direct invocation:** present ranked findings immediately. A direct
  `/wk-design-review` (or auto mode) IS approval to report — **do not re-ask**.
- **HARD RULE — Never auto-apply UI fixes.** Fixes are proposals; the human
  decides.
- **Consult Mode** (`consult <pr|path>`, e.g. `wk-pr-review`): run Steps 1–4,
  return compact structured findings
  (`severity · location · principle · user harm · fix`) for changed surfaces
  only — no comments posted, no commits, no edits, and **no browser tab opened
  for the user**. Clean diff → explicitly return `"no design concerns"`
  (silence reads as unreviewed).
