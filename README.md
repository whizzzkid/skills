# whizzzkid/skills (Antigravity Web Lightweight Branch)

> **Lightweight distribution branch (`antigravity`)** — **16 core skills** (33 files under `skills/`, ~114 KiB total
> `SKILL.md`) distilled from the 65-skill `main` branch for **Antigravity Web**'s skill-count, file-count, and size
> budgets. Zero `references/` subdirectories and zero Claude Code hook dependencies; all guiding principles and hard
> rules are distilled inline.

Compatible with the [Agent Skills](https://github.com/vercel-labs/skills) specification and directly importable into
Antigravity Web.

## Installation (Antigravity Web)

1. In Antigravity Web, open **Customizations → Skills** and import `whizzzkid/skills` from the **`antigravity`** branch.
2. Or install via CLI:

```bash
npx skills add whizzzkid/skills#antigravity
```

## Available Skills

The canonical index with absorbed-skill lineage lives in [skills/README.md](skills/README.md). This table is kept in
sync with it by the `check-readme-index` pre-commit hook.

### Pull Request

| Skill | Description |
|---|---|
| [pr](skills/pr/) | Full PR authoring lifecycle — dynamic base, draft-first, submitted self-review, stacking/splitting, takeover |
| [pr-resolve](skills/pr-resolve/) | Branch sync + batched review-comment triage, consult-first fixes, replies, thread resolution, CI re-poll |
| [pr-review](skills/pr-review/) | Critical code review (`light`/`medium`/`heavy`), empirical verification, pending reviews, fail-closed approve |
| [adversarial-review](skills/adversarial-review/) | Single pre-merge verification gate — fresh zero-context reviewer + skeptic, `.review-playground/` repro |
| [pr-merge](skills/pr-merge/) | Explicit merge gate (`model-invocable: false`) — live CI/thread checks, stacked-child retargeting, ruleset merge |

### Tools

| Skill | Description |
|---|---|
| [gh](skills/gh/) | Safe `gh` CLI operations — token hygiene, gated body edits, PENDING-review guards, live CI triage |
| [docker](skills/docker/) | Linux containers, devcontainers & `mise` runtimes — verified `FROM` tags, env audits, loopback ports, safe prune |

### Workflows

| Skill | Description |
|---|---|
| [workflow](skills/workflow/) | Master dev orchestrator — branch pre-flight, grill/scope gate, subtractive edits, Phase 3.5 audit, CI loop |
| [workstyle](skills/workstyle/) | Universal code quality, formatting & behavioral-first testing — naming, structure, async, docs, errors, mutation |
| [workstyle-langs](skills/workstyle-langs/) | Per-language, shell & HTTP idioms — TS/JS, Python, Go, Rust, Ruby/Rails, Astro, portable Shell, transport-safe `curl` |
| [commit](skills/commit/) | Conventional commits with single emoji, `Assisted-by:` trailer, hook preservation, explicit staging, safe push |
| [arch-review](skills/arch-review/) | Critical system-design & RFC evaluation — primary-source rule, 8 lenses, empirical checks, HTML playground |
| [design-review](skills/design-review/) | Principal-level UX/UI & WCAG 2.2 AA review — baseline tokens, 8 lenses, dark patterns = blocker, light+dark render |
| [docs](skills/docs/) | Documentation, Markdown & Mermaid craft — claim-grounding, 120-col wrap, link checks, GitHub-safe Mermaid |
| [tone](skills/tone/) | User voice for outbound human copy (including Slack `mrkdwn`) + concise answer-shape discipline |
| [calver](skills/calver/) | Generate UTC CalVer version strings (`YYYY.MM.DD-HHMMSS`) — replaces semver |

## What Was Dropped vs. `main`

- **Claude Code / local-loop skills** (`learn`, `retro`, `sharpen`, `skill`, `env`, `scope-guard`, `worktree-cleanup`):
  replaced by Antigravity native `/learn` and `agy-customizations`, with repo-scoped search and secret-masking rules
  folded into [`wk-workflow`](skills/workflow/README.md).
- **Unavailable external CLIs / MCPs / macOS tools** (`sitrep`, `self-perf`, `team-hud`, `jira`, `datadog`,
  `cloudsmith`, `silverbullet`, `renovate`): not present in Antigravity Web's remote Linux VM.
- **Covered by Antigravity Web built-ins** (`cal`, `preso`): handled by Antigravity's built-in `gcalendar`,
  `generative_ui`, and `gslides` plugins.
- **Historical `references/*.md` logs** (~1,610 files): pruned to meet Antigravity Web's file-count budget; all
  load-bearing principles were distilled inline into the 16 `SKILL.md` files.

## License

MIT — see [LICENSE](LICENSE).
