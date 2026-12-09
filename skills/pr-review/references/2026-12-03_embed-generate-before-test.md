---
class: one-off
source: learnings/skills/pr-review/2026-12-03_embed-generate-before-test.learned.md
date: 2026-12-03
skill: wk-pr-review
---

**Scenario** — Replaying a Go module's test claim in a scratch worktree, where the build embeds (`go:embed`) a
directory that a `//go:generate` step creates and that is gitignored.

**Symptom** — `go test ./...` fails at setup with `pattern all:<dir>: no matching files found` before any test runs.
It passes once `go generate ./...` has run.

**Fix** — Run the repo's own test entrypoint (Makefile, CI step, package script), which runs the generate step. If the
replay calls `go test` directly, run `go generate ./...` first. A setup failure is a wrong-runner failure, so the claim
is not Refuted.

**Why not promoted** — Already covered at rule level: `SKILL.md` Phase 1 Claims, empirical-claims sub-bullet ("Take
the runner from the repo's test entrypoint …; a wrong-runner failure is not that run"). Not escalated: the agent ran
the generate step and did not score the claim Refuted, so the rule held in the same session. This file only records the
Go embed case.

**Variant (2026-12-09)** — The embedded dir may be staged by a Dockerfile or CI step rather than `go:generate`. Read
that step and reproduce it before calling the run red; the same wrong-runner rule applies. Not escalated: the report
names the trap, not a claim scored Refuted on it.
