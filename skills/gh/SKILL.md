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
  version: '2026.12.21-082123'
  model:
    openai: gpt-5.6-terra
---

# GitHub CLI & CI Triage

Activate before any `gh` command or GitHub PR, issue, review, or CI interaction.

- **HARD RULE — no size or surface exemption.** Every `gh` write (`pr create/edit/comment/review`, `issue comment`,
  `api` POST/PATCH/DELETE, replies, reactions, thread resolutions) obeys this skill — "just a comment" / "one line"
  is never an exemption. Apply `wk-tone` for human voice. Read-only calls honor Step 1 scoping and skip the footer.

## Step 1: Token Precedence, `$GITHUB_ORG` & Discovery

- `GH_TOKEN`, then `GITHUB_TOKEN`, override stored keyring creds. Never print or inspect token values.
- Stored/keyring auth confirmed → unset both at every `gh` call: `env -u GH_TOKEN -u GITHUB_TOKEN gh ...`.
- Unexpected auth error → compare `gh auth status` vs `env -u GH_TOKEN -u GITHUB_TOKEN gh auth status`. If unset works,
  rerun only the affected command with both unset; never mutate login config.
- **Optional `$GITHUB_ORG` (never block personal repos):**
  - **Set:** add `--owner="$GITHUB_ORG"` to `gh search` and filter notifications
    (`.repository.owner.login == env.GITHUB_ORG`); warn (don't block) when current repo owner differs.
  - **Unset, explicit `owner/repo` / "all orgs", or current-repo command (`gh pr view`):** skip org filter.
- **Review queue = union of sources:** `gh search` caps at 30 and omits team requests.
  - Check `gh api -X GET search/issues -f q="<query>" --jq .total_count`; pass `--limit` above `total_count` (count ==
    limit means truncated).
  - Discover user team slugs and union `team-review-requested:<org>/<slug>`:
    `gh api user/teams --paginate --jq '.[] | select(.organization.login == env.GITHUB_ORG) | .slug'`.
  - Verify `review_requested` notifications against live `GET repos/{owner}/{repo}/pulls/{n}` (stale notifications
    outlive merged/closed/reviewed PRs).
  - Report queue counts as `"at least N"` and name the unioned sources.
- **`gh pr view --repo`:** pass `<number-or-url>` before `--repo` (required for `--web`); omit `--repo` for
  current-branch inference.
- **`gh --jq` takes no `--arg`:** pipe `gh ... --json ...` to `jq --arg k "$v" ...` whenever a projection needs shell
  variables.
- **Platform-behavior verification:** never assert how a GitHub keyword, event, or API field behaves from memory —
  verify via loaded skill or a live probe; if unverified, label `"unverified"` and give the post-event check. Note:
  `closingIssuesReferences` lists **issues only** (empty proves nothing about a PR); a closed PR's closing link appears
  as `ClosedEvent.closer` (manual close leaves `closer` null).

## Step 2: Safe GitHub Writes & Shared GraphQL

- **Build JSON with `jq -n`, never heredocs** (prevents `HTTP 400 "Problems parsing JSON"`). Resolve exact repo names
  from `gh repo view --json owner,name`, never URL slugs (underscores normalize to hyphens in URLs).
- **Line anchors vs. file-level comments:** `POST /pulls/{n}/reviews` `comments[]` accept line/position anchors only
  (`subject_type: file` 422s). File-level comments exist only on the single-comment endpoint
  (`POST /pulls/{n}/comments` with `subject_type: file`, which publishes immediately). Put off-diff findings in a
  pending review's top-level `body`.
- **Inline reply IDs & endpoints:** prefer `POST /pulls/{n}/comments/{id}/replies` with integer REST `id` / GraphQL
  `databaseId` (GraphQL node IDs `PRRC_...` 404). Single-comment `GET /pulls/comments/{id}` has no PR number; a stale
  `GET` 404 does not prove `/replies` fails.
- **Reactions:** use the reactions API (`gh api repos/{owner}/{repo}/pulls/comments/{id}/reactions -f content="+1"`;
  values: `+1 -1 laugh confused heart hooray rocket eyes`) — never substitute emoji text, and **never react without an
  in-thread reply**.
- **HARD RULE — check PENDING reviews before thread replies.** Query `GET repos/{owner}/{repo}/pulls/{n}/reviews` for
  acting user's `state == "PENDING"`. GraphQL silently joins drafts (`state: "PENDING"`); REST `/replies` 422s
  (`one pending review`).
  - Pending review found or 422 → stop and ask user to submit/discard draft or approve adding replies. Never
    submit/delete their draft; never move thread answers to issue comments; resolve a thread only after its reply is
    visible (never in the same chained command).
- **HARD RULE — gate read-modify-write PR/issue body edits on the read.** Run from repo or pass `-R owner/repo`. Never
  stream edits through `sed`/`awk` into `--body`. PATCH only when read exits 0, captured file is non-empty (`test -s`),
  and every target substring is present (`command grep -qF`). Any gate fails → stop. Re-fetch after write. Blanked body
  → restore node 1 from GraphQL `userContentEdits`.
- **HARD RULE — wait for created IDs before cross-linking.** Any comment/edit citing a newly created PR/issue number,
  comment ID, or run ID runs in a later tool call after reading stdout — never in the same parallel batch (PRs and
  issues share one sequence).
- **Retarget PR base:** for non-stacked PRs, prefer `gh api -X PATCH repos/{owner}/{repo}/pulls/{n} -f base=<branch>`
  (falls back cleanly when `gh pr edit --base` GraphQL 500s).
- **HARD RULE — terse outbound bodies: the point, then the footer.** Applies to reviews, inline comments, replies, and
  conversation comments (PR/issue descriptions use their template).
  - First line = verdict, answer, ask, or finding. Top-level bodies default to one line.
  - Inline shape: `**<severity>:** <what is wrong, code ref>. <ask or fix>?`
  - Drop UI pointers ("see inline"), filler ("looks right", "solid"), and agent process notes (report those in chat).

### Shared GraphQL: Unresolved Review Threads & Resolution

Canonical queries referenced by `wk-pr`, `wk-pr-resolve`, `wk-pr-review`, and `wk-pr-merge`:

```bash
# Unresolved, non-outdated review threads (REST /pulls/{n}/comments lacks isResolved/isOutdated)
gh api graphql -f query='
  query($owner:String!, $repo:String!, $number:Int!) {
    repository(owner:$owner, name:$repo) {
      pullRequest(number:$number) {
        reviewThreads(first:100) {
          nodes { id isResolved isOutdated path line
            comments(first:1) { nodes { author { login } body } }
          }
        }
      }
    }
  }' -F owner="{owner}" -F repo="{repo}" -F number={number} \
  --jq '.data.repository.pullRequest.reviewThreads.nodes
        | map(select(.isResolved == false and .isOutdated == false))'

# Resolve a thread (only in a separate step after the reply is published)
gh api graphql -f query='
  mutation($threadId: ID!) {
    resolveReviewThread(input: {threadId: $threadId}) { thread { isResolved } }
  }' -f threadId="THREAD_NODE_ID"
```

## Step 3: Outbound Footer Placement & Pre-Emit Gate

- **HARD RULE — canonical outbound footer on every agent-authored outbound body** (GitHub PR descriptions, reviews,
  inline comments, replies, conversation comments, factual status/lifecycle comments, and non-GitHub external bodies).
  Paste verbatim — never hand-write, paraphrase, or use commit `Assisted-by:` / `🦾 Generated with` here:

```markdown
---
<sup>Generated using [wk-skills](https://github.com/whizzzkid/skills/tree/main@%7B<UTC>%7D) and multiple agents/models. DM me your feedback.</sup>
```

- **Point-in-time pin:** stamp `<UTC>` via `date -u +%Y-%m-%dT%H:%M:%SZ`. URL-encode **only** `{`→`%7B` and `}`→`%7D`;
  keep `@`, `T`, `:`, `Z` literal (raw braces 404).
- **Placement:** build as `"\n\n---\n<sup>..."` — a **blank line** before `---` is mandatory (single `\n` renders the
  prior line as a GFM setext H2). Footer is the last content (nothing follows it); single attribution line per body
  (replaces any host-injected line). Append after skill-specific footers; never duplicate on body edits (re-fetch
  server body to confirm placement). Embedded ` ```suggestion ` fences and body-less mutations are exempt.
- **HARD RULE — run the pre-emit gate on every final body before every POST** (for reviews, check `jq -r '.body, .comments[].body'`):

```bash
grep -qF 'DM me your feedback.</sup>' <<<"$body" || echo "REJECT: canonical footer absent"
grep -qF '🦾 Generated with' <<<"$body" && echo "REJECT: commit-trailer variant present"
grep -qE 'tree/main@%7B[0-9T:Z-]+%7D' <<<"$body" || echo "REJECT: footer link not pinned to post-time snapshot"
awk 'prev!="" && $0=="---"{f=1} {prev=$0} END{exit f}' <<<"$body" || echo "REJECT: non-blank line directly above ---  → renders as setext H2 heading"
(( $(command grep -ciE 'generated (with|using)' <<<"$body") <= 1 )) || echo "REJECT: more than one attribution line"
```

- Copy these patterns verbatim (or `grep -F "$footer"` from the rendered variable). Any `REJECT` blocks the write.

## Step 4: Stacks, CI Status & Merge Readiness

- **Stack topology vs. live PR state:** `gh stack view --json` `branches[].head` can lag remote — always resolve live
  `gh pr view <n> --json headRefOid` before CI/merge gates.
  - Untracked GitHub-created stacks read "not in a stack" → import first via `gh stack checkout <pr-url>`.
  - **Locked bases on native stacks:** `gh pr edit --base` fails `Cannot change the base branch because the pull request
    is part of a stack` — never retry it or fall back to REST; use `gh stack` (`sync`, `merge`).
- **Heterogeneous `statusCheckRollup`:** inspect both `.status`/`.conclusion` (CheckRun) and `.state` (Status);
  project `{n: (.name // .context), r: (.conclusion // .state)}`. Empty rollup != green. Confirm rollup `headRefOid`
  matches `git ls-remote origin "refs/heads/$branch"`. Filter required checks with
  `gh pr checks --json name,state,required | jq 'select(.required==true)'`.
- **HARD RULE — verify live terminal JSON state; never trust watch exit codes alone.** Exit 0 from
  `gh pr checks --watch` is not proof of green; non-zero also covers 404/network errors. Keep stderr (never
  `2>/dev/null`). After any exit, re-query rollup or `gh run view <id> --json status,conclusion` (`status != "completed"`
  → re-watch). Resolve run IDs from pushed SHA (`gh run list --commit <sha> --json databaseId,status,conclusion`).
- **Hand-rolled background watch loops prove every poll parsed:** never foreground-poll; background watches announce
  URL + failing step + next action.
  - Print the **first poll** and read it before trusting the watch.
  - Fail fast: `out=$(gh ...) || exit 2; [[ -n "$out" ]] || exit 2`.
  - Resolve tip every poll via `git ls-remote origin "refs/heads/$branch" | cut -f1` (full 40-char SHA, never short SHA
    or hardcoded run/build ID); cap consecutive empty/`none` polls (e.g. `>= 20` → exit non-zero).
  - Match only explicit non-terminal states (`QUEUED|IN_PROGRESS|PENDING`), anchored on expected head SHA prefix when
    present; `*)` prints raw value and exits non-zero. Under `bash -c`, pass `--jq` as a positional arg.
- **HARD RULE — branch rulesets/protection are authoritative for merge blockers, never workflow YAML.** Query both
  sources before claiming a check is advisory or diagnosing `BLOCKED`:

```bash
gh api "repos/{owner}/{repo}/rules/branches/{branch}" \
  --jq '[.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context]'
gh api "repos/{owner}/{repo}/branches/{branch}/protection/required_status_checks" --jq '.contexts'  # 404 = no classic rule
```

- **`BLOCKED` with green checks:** compare ruleset `required_status_checks` contexts against HEAD's full
  `statusCheckRollup` names (`.name // .context`) and compute `required - observed`. Check
  `strict_required_status_checks_policy` (`BLOCKED` != branch-behind without it) and verify all PR commits when
  `required_signatures` is active (`repos/{owner}/{repo}/pulls/{n}/commits` where `.commit.verification.verified == false`).
- **Effective merge methods:** read `repos/{owner}/{repo}/rulesets/{id}` `allowed_merge_methods` (not `gh repo view`).

## Step 5: Generic CI Failure Triage

- **Investigate only your own branches:** verify `gh pr view "$PR" --json headRefName,author --jq '.headRefName + " " + .author.login'`
  before debugging; unfamiliar → stop.
- **Never predict build outcomes** — fetch actual CI state after every push.
- **HARD RULE — check branch currency first:** `git rev-list --count origin/main..HEAD`; behind base → sync first,
  rebuild second.
- **Missing job = unwired gate, not a pass:** guard job names with `// ""` (`select(.name // "" | test($s))` — null
  names abort `test()`). 0 matching jobs → grep repo for CI wiring and report unwired.
- **HARD RULE — classify infra vs. code from job logs before blaming the diff.** Investigate `failed` jobs before
  `broken` ones (`broken` is rarely root cause). Inspect failing logs (`gh run view --log-failed`):
  - Infra markers (executor setup error, `exit code -1`, runner lost/terminated, transient network/registry outage) →
    retry job, don't touch diff. Check if pre-existing on base branch.
  - **≥2 consecutive identical retries/rebuilds** → classify as infra-side and stop diagnosing.
  - **Retry fallback:** if retry/mutation API is unavailable on an infra failure, use
    `git commit --allow-empty -m "ci: 👷 retry infra failure"`.
  - **`canceled` is unexplained, not infra** — read its log and the canceling job (fail-closed gates cancel builds).
- **Report trigger and cause separately** ("triggered by push; step X failure is pre-existing/infra").
- **CI env & mirrored images:** wire new env vars at every layer (workflow, compose, Dockerfile) or they drop silently.
  Internal image mirrors may be pre-seeded, not pull-through — verify exact repo/tag exists before pinning; absent →
  reuse an existing pipeline image + install toolchain.

## Step 6: History Purge & Gated Retries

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
