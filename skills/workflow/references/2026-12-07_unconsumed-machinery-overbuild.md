---
class: principle
source: learnings/skills/workflow/2026-12-07_unconsumed-machinery-overbuild.learned.md
date: 2026-12-07
skill: wk-workflow
---

# Weigh every addition against the user's stated goal

**Rule** — Each new prompt, flag, or config key has a reader in the same change (grep before committing; none →
delete). Prefer the tool's native commands; a wrapper subcommand saves real keystrokes, stays a few lines, and passes
everything else through. When the user's process choice forces a workaround, name the standard alternative ("this is
X done by hand; X is simpler") before automating it. A non-interactive run never overwrites a stored machine fact.
Tests that run a tool's `init`/`apply` run only in a container.

**Why** — In a setup migration the agent added an init prompt and a derived flag no template read, a long wrapper that
diverged from the tool's own commands, auto-apply hooks, and a hand-rolled branch → CI → push-to-default flow after the
user picked direct-to-default with required checks. A template blanked a stored account fact on any headless signal,
and tests ran the tool's `init` on the host. Each piece was locally justified; together they left the user unable to
understand or recover their own setup.

**Verification** — The report is a session correction (`verified-against-source: yes`); the rule set was checked
against installed `SKILL.md` text rather than the narrative: *Subtractive-first* and the phase-scoped deliverable rule
cover removal-first and later-phase config, but no rule required a reader for a new config fact, preferred native
commands over a wrapper, required naming the simpler alternative, or protected stored facts on headless runs.

**Classification** — `partial`, principle; high severity → MUST-FOLD as a Phase 2 HARD RULE plus a container-only
clause on the Phase 3 execution-environment HARD RULE. Not a re-violation of an installed rule, so no escalation.

**Where** — `skills/workflow/SKILL.md` → Phase 2 (after *Subtractive-first*) and Phase 3 opening HARD RULE; README
*Noteworthy*.
