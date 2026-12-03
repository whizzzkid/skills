---
skill: wk-pr-review
date: 2026-12-03
type: surprise
severity: low
verified-against-source: yes
---

Go test runs can fail at setup because a `go:embed` directory is gitignored and generated.

**What happened:** `go test ./...` failed with `pattern all:<dir>: no matching files found` until `go generate ./...` ran.

**Root cause:** The embedded directory is produced by a `//go:generate` copy step and is not checked in.

**Suggested fix:** When replaying test claims for a Go module, run `go generate ./...` first if the build references a
missing embed pattern; treat a setup failure as wrong-runner, not Refuted.
