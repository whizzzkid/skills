# wk-skills Index (Antigravity Web Lightweight Edition)

> **16 core skills** organized into three groups — distilled from the 65-skill `main` branch for **Antigravity Web**.
> Zero `references/` subdirectories, zero Claude Code hooks, and every guiding principle/hard rule distilled inline into
> compact `SKILL.md` files (~114 KiB total across all 16 skills; 33 files total under `skills/`).
>
> See [AGENTS.md](../AGENTS.md#readme-maintenance) for maintenance rules. The root [README.md](../README.md) carries a
> mirror table kept in sync by `check-readme-index`.

---

## Quick Start (Antigravity Web)

Import this branch directly in **Antigravity Web** (`Customizations > Skills` → import from `whizzzkid/skills`, branch
`antigravity`), or install locally via:

```bash
npx skills add whizzzkid/skills#antigravity
```

Skills activate automatically when the agent detects a matching context, or invoke manually via `/wk-<name>`.

---

## Skill Groups

### 🔀 Pull Request — PR lifecycle management (5 skills)

| Skill | Purpose | Absorbs | Invocation |
|---|---|---|---|
| [`wk-pr`](./pr/README.md) | Full PR authoring lifecycle — dynamic base, draft-first, submitted self-review, stacking/splitting, takeover | `self-review`, `pr-break`, `pr-takeover` | User + Model |
| [`wk-pr-resolve`](./pr-resolve/README.md) | Branch sync + batched review-comment triage, consult-first fixes, replies, thread resolution, CI re-poll | `pr-update` | User + Model |
| [`wk-pr-review`](./pr-review/README.md) | Critical code review (`light`/`medium`/`heavy`), empirical verification, pending reviews, fail-closed approve | — | User + Model |
| [`wk-adversarial-review`](./adversarial-review/README.md) | Single pre-merge verification gate — fresh zero-context reviewer + skeptic, `.review-playground/` repro | — | Auto (pre-merge) |
| [`wk-pr-merge`](./pr-merge/README.md) | Explicit merge gate — live CI/thread checks, mandatory stacked-child retargeting, ruleset merge method | — | User only |

---

### 🛠️ Tools — GitHub & container craft (2 skills)

| Skill | Purpose | Absorbs | Invocation |
|---|---|---|---|
| [`wk-gh`](./gh/README.md) | Safe `gh` CLI operations — token hygiene, gated body edits, PENDING-review guards, live CI triage | `buildkite` (generic CI triage) | Auto (on `gh` use) |
| [`wk-docker`](./docker/README.md) | Linux containers, devcontainers & `mise` runtimes — verified `FROM` tags, env audits, loopback ports, safe prune | `devcontainer`, `colima` (prune), `mise` | User + Model |

---

### ⚙️ Workflows — development process & code craft (9 skills)

| Skill | Purpose | Absorbs | Invocation |
|---|---|---|---|
| [`wk-workflow`](./workflow/README.md) | **Master orchestrator** — branch pre-flight, grill/scope gate, subtractive implementation, Phase 3.5 audit, CI loop | `plan`, `refactor`, `find-cli`, `scope-guard`, `env` | Auto (any dev task) |
| [`wk-workstyle`](./workstyle/README.md) | Universal code quality, formatting & behavioral-first testing — naming, structure, async, docs, errors, mutation rigor | 8 universal `workstyle-*`, `testing-skeleton`, `format` | Auto (before commit) |
| [`wk-workstyle-langs`](./workstyle-langs/README.md) | Per-language, shell & HTTP idioms — TS/JS, Python, Go, Rust, Ruby/Rails, Astro, portable Shell, transport-safe `curl` | 8 lang `workstyle-*`, `curl` | Auto (on lang/shell edits) |
| [`wk-commit`](./commit/README.md) | Conventional commits with single emoji, `Assisted-by:` trailer, hook preservation, explicit staging, safe push | — | User + Model |
| [`wk-arch-review`](./arch-review/README.md) | Critical system-design & RFC evaluation — primary-source rule, 8 lenses, empirical checks, HTML playground | — | User + Model |
| [`wk-design-review`](./design-review/README.md) | Principal-level UX/UI & WCAG 2.2 AA review — baseline tokens, 8 lenses, dark patterns = blocker, light+dark render | — | User + Model |
| [`wk-docs`](./docs/README.md) | Documentation, Markdown & Mermaid craft — claim-grounding, 120-col wrap, link checks, GitHub-safe Mermaid | `markdown`, `mermaid` | Auto (on `.md`/docs) |
| [`wk-tone`](./tone/README.md) | User voice for outbound human copy (including Slack `mrkdwn`) + concise answer-shape discipline | `slack`, `concise` | Auto (outbound copy) |
| [`wk-calver`](./calver/README.md) | Generate UTC CalVer version strings (`YYYY.MM.DD-HHMMSS`) — replaces semver | — | Auto (on version bumps) |

---

## Development Workflow

```mermaid
flowchart TD
    START(["Any dev task"]) --> WF["wk-workflow"]
    WF --> STYLE["wk-workstyle + wk-workstyle-langs"]
    WF --> DOCS["wk-docs"]
    STYLE --> COMMIT["wk-commit"]
    COMMIT --> ADV["wk-adversarial-review"]
    ADV --> PR["wk-pr"]
    PR --> GH["wk-gh (CI + API safety)"]
    GH --> REVIEW["wk-pr-review"]
    REVIEW --> RESOLVE["wk-pr-resolve"]
    RESOLVE --> MERGE["wk-pr-merge"]

    style WF fill:#4a90e2,color:#fff
    style ADV fill:#d0021b,color:#fff
    style STYLE fill:#8e44ad,color:#fff

    click WF href "https://github.com/whizzzkid/skills/blob/antigravity/skills/workflow/README.md" _blank
    click STYLE href "https://github.com/whizzzkid/skills/blob/antigravity/skills/workstyle/README.md" _blank
    click DOCS href "https://github.com/whizzzkid/skills/blob/antigravity/skills/docs/README.md" _blank
    click COMMIT href "https://github.com/whizzzkid/skills/blob/antigravity/skills/commit/README.md" _blank
    click ADV href "https://github.com/whizzzkid/skills/blob/antigravity/skills/adversarial-review/README.md" _blank
    click PR href "https://github.com/whizzzkid/skills/blob/antigravity/skills/pr/README.md" _blank
    click GH href "https://github.com/whizzzkid/skills/blob/antigravity/skills/gh/README.md" _blank
    click REVIEW href "https://github.com/whizzzkid/skills/blob/antigravity/skills/pr-review/README.md" _blank
    click RESOLVE href "https://github.com/whizzzkid/skills/blob/antigravity/skills/pr-resolve/README.md" _blank
    click MERGE href "https://github.com/whizzzkid/skills/blob/antigravity/skills/pr-merge/README.md" _blank
```

---

## Anti-Drift

`skills/README.md` is an **owned artifact**, not generated documentation. See
[AGENTS.md § README Maintenance](../AGENTS.md#readme-maintenance) for the full maintenance contract.
