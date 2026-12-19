# wk-design-review

Principal-level UX, visual, interaction, information-architecture, and
accessibility review. Evaluates UI diffs, design systems, CSS/tokens, and
design docs against eight design principles — judging by principle, never
taste — and returns severity-ranked findings with concrete fixes.

**Version:** `2026.12.19-064804`

## Trigger

- `/wk-design-review <path-or-url>` — review a design doc, UI file, or live URL
- `/wk-design-review consult <pr-or-path>` — Consult Mode returning compact
  structured findings only
- `/wk-design-review write <topic>` — draft or critique a UX specification
- Auto-invoked in Consult Mode by [`wk-pr-review`](../pr-review/README.md) when
  a diff touches design surfaces

## Key Phases

1. **Gather & baseline** — inspect touched design surfaces, establish the
   existing design language (tokens, theme, components, `design.md`), render
   live UI in **both light and dark themes** via the Antigravity browser
   subagent or Chrome DevTools MCP, and verify the render target is not a stale
   listener.
2. **Evaluate (Eight Lenses)** — Consistency & tokens, Visual hierarchy,
   Accessibility (WCAG 2.2 AA: 4.5:1 contrast, focus order, semantic HTML,
   ≥24×24px targets, `prefers-reduced-motion`), Interaction & feedback, State
   coverage (empty/loading/error/disabled/overflow), Content & clarity,
   Responsive & adaptive, and Cognitive load.
3. **Hunt anti-patterns** — hardcoded values bypassing tokens, contrast
   failures, missing states, `div`/`span` buttons, modal stacking, and dark
   patterns (always `blocker`).
4. **Rank & deliver** — findings ordered `blocker` · `major` · `minor` · `nit`
   with location, heuristic violated, user harm, and concrete fix.

## Hard Rules & Integration

- **Baseline first:** never flag an inconsistency without first checking the
  repo's existing design tokens and components.
- **Both themes + verified target:** sign off theme-aware UI only after
  rendering light and dark modes and confirming the target listener matches the
  diff (else fall back to static source analysis explicitly).
- **Never auto-apply UI fixes:** design fixes are proposals; the human decides.
- **Scope boundary:** owns UX, visual, interaction, IA, and accessibility;
  [`wk-arch-review`](../arch-review/README.md) owns system architecture.
- **Consult Mode:** [`wk-pr-review`](../pr-review/README.md) invokes this skill
  on UI diffs and folds structured findings into the PR review (`"no design
  concerns"` when clean).
