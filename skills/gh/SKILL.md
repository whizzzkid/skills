---
name: wk-gh
description: >-
  Use for all GitHub CLI (gh) operations, PR/issue writes, review threads,
  CI status verification, and failure triage. Enforces optional $GITHUB_ORG
  scoping, token precedence, gated body edits, pending-review checks, live
  JSON CI verification, and canonical outbound footers.
model: sonnet
effort: low
model-invocable: true
user-invocable: false
license: MIT
group: tools
metadata:
  author: whizzzkid
  version: '2026.12.19-064804'
  model:
    openai: gpt-5.6-terra
---

# GitHub CLI & CI Triage

Activate before any `gh` command or GitHub PR, issue, review, or CI interaction.

- **HARD RULE — no size or surface exemption.** Every `gh` write (`pr create/edit/comment/review`, `issue comment`,
  `api` POST/PATCH/DELETE, replies, reactions, thread resolutions) obeys this skill. Apply `wk-tone` for human voice.
  Read-only calls honor auth/org scoping and skip the footer.

## Step 1: Token Precedence & Optional `$GITHUB_ORG`

- `GH_TOKEN`, then `GITHUB_TOKEN`, override stored keyring creds. Never print or inspect token values.
- Stored/keyring auth confirmed → unset both at every `gh` call: `env -u GH_TOKEN -u GITHUB_TOKEN gh ...`.
- Unexpected auth error → compare `gh auth status` vs `env -u GH_TOKEN -u GITHUB_TOKEN gh auth status`. If unset works,
  rerun only the affected command with both unset; never mutate login config.
- **Optional `$GITHUB_ORG` (never block personal repos):**
  - **Set:** add `--owner="$GITHUB_ORG"` to `gh search` and filter notifications
    (`.repository.owner.login == env.GITHUB_ORG`); warn (don't block) when current repo owner differs.
  - **Unset, explicit `owner/repo` / "all orgs", or current-repo command (`gh pr view`):** skip org filter.
- **Review queue = union of sources:** `gh search` defaults to 30 and omits team requests. Pass `--limit` above
  `search/issues` `total_count`, union `team-review-requested:<org>/<slug>`, and verify `review_requested`
  notifications against live `GET repos/{owner}/{repo}/pulls/{n}`.
- Pass `<number-or-url>` before `--repo` on `gh pr view --repo`; omit `--repo` for current-branch inference.

## Step 2: Safe GitHub Writes

- Build JSON with `jq -n`, never heredocs. Resolve repo names from API, not URLs. Review `comments[]` take line
  anchors only — put off-diff findings in the review body.
- **HARD RULE — check PENDING reviews before thread replies.** Query `GET repos/{owner}/{repo}/pulls/{n}/reviews` for
  acting user's `state == "PENDING"`. GraphQL joins drafts invisibly; REST `/replies` 422s (`one pending review`).
  - Pending review found or 422 → stop and ask user to submit/discard draft or approve adding replies. Never
    submit/delete their draft; never move thread answers to issue comments; resolve a thread only after reply is
    visible (never in the same chained command).
- **HARD RULE — gate read-modify-write PR/issue body edits on the read.** Run from repo or pass `-R owner/repo`. PATCH
  only when read exits 0, captured file is non-empty (`test -s`), and every target substring is present
  (`command grep -qF`). Any gate fails → stop. Re-fetch after write. Blanked body → restore via GraphQL
  `userContentEdits`.
- **HARD RULE — wait for created IDs before cross-linking.** Any comment/edit citing a newly created PR/issue number,
  comment ID, or run ID runs in a later tool call after reading stdout — never in the same parallel batch (PRs and
  issues share one sequence).
- **HARD RULE — terse outbound bodies: the point, then the footer.** Applies to reviews, inline comments, replies, and
  conversation comments (PR/issue descriptions use their template).
  - First line = verdict, answer, ask, or finding. Top-level bodies default to one line.
  - Inline shape: `**<severity>:** <what is wrong, code ref>. <ask or fix>?`
  - Drop UI pointers ("see inline"), filler ("looks right", "solid"), and agent process notes (report those in chat).
- **HARD RULE — canonical outbound footer:** end every agent-authored outbound body verbatim (pin `<UTC>` via
  `date -u +%Y-%m-%dT%H:%M:%SZ`; replaces any host-injected line; never use commit `Assisted-by:` here):

```markdown
---
<sup>Generated using [wk-skills](https://github.com/whizzzkid/skills/tree/main@%7B<UTC>%7D) and multiple agents/models. DM me your feedback.</sup>
```

## Step 3: CI Status, Watch Loops & Merge Readiness

- **Live PR head:** resolve `gh pr view <n> --json headRefOid` before CI/merge gates; never trust cached stack state.
- **Heterogeneous `statusCheckRollup`:** inspect both `.status`/`.conclusion` (CheckRun) and `.state` (Status). Empty
  `statusCheckRollup` != green — check if queued or unwired.
- **HARD RULE — verify live terminal JSON state; never trust watch exit codes alone.** Exit 0 from
  `gh pr checks --watch` is not proof of green; non-zero also covers 404/network errors.
  - Keep stderr (never `2>/dev/null`). After any exit, re-query rollup or `gh run view <id> --json status,conclusion`.
    `status != "completed"` → re-watch; only completed non-passing conclusions are red.
  - Resolve run IDs from pushed SHA (`gh run list --commit <sha> --json databaseId,status,conclusion`), not "latest".
- **Hand-rolled poll loops prove every poll parsed:** never foreground-poll; background watches announce URL + failing
  step + next action. Fail fast: `out=$(gh ...) || exit 2; [[ -n "$out" ]] || exit 2`. Match only explicit non-terminal
  states (`QUEUED|IN_PROGRESS|PENDING`); `*)` prints raw value and exits non-zero. Under `bash -c`, pass `--jq` as a
  positional arg.
- **HARD RULE — branch rulesets/protection are authoritative for merge blockers, never workflow YAML.** Query both
  sources before claiming a check is advisory or diagnosing `BLOCKED`:

```bash
gh api "repos/{owner}/{repo}/rules/branches/{branch}" \
  --jq '[.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context]'
gh api "repos/{owner}/{repo}/branches/{branch}/protection/required_status_checks" --jq '.contexts'
```

## Step 4: Generic CI Failure Triage

- **Never predict build outcomes** — fetch actual CI state after every push.
- **HARD RULE — check branch currency first:** `git rev-list --count origin/main..HEAD`; behind base → sync first,
  rebuild second.
- **Missing job = unwired gate, not a pass:** 0 matching jobs → grep repo for CI wiring and report unwired.
- **HARD RULE — classify infra vs. code from job logs before blaming the diff.** Inspect failing logs
  (`gh run view --log-failed`):
  - Infra markers (executor setup error, `exit code -1`, runner lost/terminated, transient network/registry outage) →
    retry job, don't touch diff. Also check if pre-existing on base branch.
  - **`canceled` is unexplained, not infra** — read its log and the canceling job (fail-closed gates cancel builds).
- **Report trigger and cause separately** ("triggered by push; step X failure is pre-existing/infra").
- **CI env forwarding:** wire new env vars at every layer (workflow, compose, Dockerfile) or they drop silently.

## Step 5: History Purge & Gated Retries

- **HARD RULE — force-push != history purge.** Probe `git ls-remote origin 'refs/pull/*'` and
  `gh api "repos/{owner}/{repo}/forks" --jq length`. Any PR ref or fork keeps old commits fetchable by SHA. Rotate
  leaked secrets first; offer only a fresh single-commit repo or GitHub Support purge.
- **Gated retries:** check `gh` exit code + non-empty output before downstream filters (`grep -v` masks failure as 0).
  Back off ≥15s; never blindly retry writes — re-query server state first.

```bash
for attempt in 1 2 3 4; do
  out=$(gh api "$endpoint" 2>/dev/null) && [[ -n "$out" ]] && break
  sleep $((attempt * 15))
done
[[ -n "$out" ]] || { echo "gh failed after retries" >&2; exit 1; }
```
