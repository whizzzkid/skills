---
class: principle
---

**Rule** — A watch command's exit status is not the CI verdict in either direction. A non-zero exit from
`gh run watch --exit-status` (or `gh pr checks --watch`) is not proof of a red run: re-query
`gh run view <id> --json status,conclusion`, re-watch while `status != "completed"`, and treat only a completed,
non-passing `conclusion` as red. Keep the watch's stderr. Resolve the run id from the pushed SHA
(`gh run list --commit <sha>`).

**Why** — `gh` exits 1 both for a failed run under `--exit-status` and for any command error. Verified: watching a
nonexistent run id exits 1 with `failed to get run: HTTP 404`. A watch started seconds after a push hit a transient
error, exited 1 with stderr discarded, and read as a CI failure while the run was still in progress and later finished
green. The mirror case (`gh pr checks --watch` exit 0 is not proof of green) was already installed; this closes the
other direction.

**Where** — `SKILL.md` → CI Status and Merge Readiness; mechanics in
[`status-check-rollup.md`](status-check-rollup.md) → "A non-zero watch exit is not proof of red".
