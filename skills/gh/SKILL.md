---
name: wk-gh
description: >-
  Activates whenever the agent uses the gh CLI or interacts with GitHub
  PRs, issues, or notifications, including every comment, reply, or reaction
  posted mid-step in another skill. Ensures all GitHub operations are scoped
  to the user's organization via $GITHUB_ORG. Prompts the user to set
  the variable if missing.
model-invocable: true
user-invocable: false
model: sonnet
effort: low
license: MIT
group: tools
env-vars:
  - GITHUB_ORG
  - GH_TOKEN
  - GITHUB_TOKEN
metadata:
  author: whizzzkid
  version: "2026.12.24-232552"
  model:
    openai: gpt-5.6-terra
    google: gemini-2.5-flash
    meta: llama-4-scout
    kimi: k2
    qwen: qwen3-30b
    cursor: composer-1.5
---

# GitHub Organization Scope

Scope every `gh` CLI and GitHub interaction to the user's organization; activate before any `gh` command or GitHub
PR, issue, or notification interaction.

**Important — HARD RULE — no size or surface exemption.** Every `gh` write fires this skill: `gh pr create`,
`gh pr edit`, `gh pr comment`, `gh issue comment`, `gh api` POST/PATCH/DELETE, `gh pr review`, reply posts, reactions,
thread resolutions. "It's just a comment" / "it's one-line" / "the user asked for it inline" are not bypass criteria.
Read-only `gh` calls (`view`, `diff`, `search`, `api` GET) still honor Step 1–2 scoping but skip Step 4 (no body to
footer).

- `Skill("wk-gh")` lands in the same turn as the write, even mid-step in another skill — an active parent skill whose
  step says "post a comment" has not loaded this one. Body voice → `wk-tone` in that turn too.
- A host-injected PR-description attribution line is not the footer: Step 4's block replaces it on every body, never
  sits beside it — one attribution line per body (pre-emit gate count).

## Step 0: Select stored vs environment credentials

- `GH_TOKEN`, then `GITHUB_TOKEN`, take precedence over stored credentials. Never print or inspect token values.
- User explicitly confirms stored/keyring authentication → preserve the login-shell environment, but remove both
  token variables at every final `gh` command boundary. Skip `gh auth status` and credential refresh:

  ```bash
  env -u GH_TOKEN -u GITHUB_TOKEN gh ...
  ```

- Authorization fails unexpectedly without explicit stored-auth confirmation → compare normal and token-unset status
  before refreshing credentials:

  ```bash
  gh auth status
  env -u GH_TOKEN -u GITHUB_TOKEN gh auth status
  ```

- Token-unset form reaches the expected account/host → rerun only the affected command with both variables removed.
  Do not mutate login state or credential configuration.

## Step 1: Check for $GITHUB_ORG

Run `echo "${GITHUB_ORG:?}"` before any `gh` command.
- **Missing/empty:** STOP — prompt `export GITHUB_ORG=your-org-name`; never infer it from the current repo.
- **Set:** proceed to Step 2.

## Step 2: Scope All Commands

Add `--owner=$GITHUB_ORG` to all `gh search` commands:

```bash
# PRs
gh search prs --owner="$GITHUB_ORG" --review-requested=@me --state=open ...
gh search prs --owner="$GITHUB_ORG" --author=@me --state=open ...

# Issues
gh search issues --owner="$GITHUB_ORG" --assignee=@me --state=open ...
```

**A review queue is a union of sources, never one search's count.** (`--review-requested=@me` omitted open
team-requested PRs that `team-review-requested:` returned; `gh search` caps at 30 results by default.)

- Pass `--limit` above the search API's `total_count`
  (`gh api -X GET search/issues -f q="<query>" --jq .total_count`); a result count equal to the limit is truncated.
- Union `team-review-requested:$GITHUB_ORG/<slug>` for each of the user's teams
  (`gh api user/teams --paginate --jq '.[] | select(.organization.login == env.GITHUB_ORG) | .slug'`).
- A `review_requested` notification outlives its request (merged, closed, already reviewed): count it only after a
  live `GET repos/{owner}/{repo}/pulls/{n}` shows it open with the user or one of their teams still requested.
- Report the queue as "at least N" and name the sources unioned.

Filter notifications to the org:

```bash
gh api notifications --jq ".[] | select(.repository.owner.login == \"$GITHUB_ORG\") | ..."
```

Issue/PR creation needs no filter — warn if the current repo is not in `$GITHUB_ORG`:

```bash
CURRENT_ORG=$(gh repo view --json owner --jq '.owner.login')
if [ "$CURRENT_ORG" != "$GITHUB_ORG" ]; then
  echo "Warning: current repo ($CURRENT_ORG) is not in $GITHUB_ORG"
fi
```

## Exceptions

Do not apply the org scope when:

- The user explicitly names a different org or repo (e.g., "check PRs on `other-org/repo`").
- The user says "all orgs", "everywhere", or "across all repos".
- The command targets the current repo specifically (e.g., `gh pr view`).
- `gh pr view --repo` requires a positional PR: pass `<number-or-url>` before `--repo` for `--web`; omit `--repo`
  when relying on current-branch inference.

Projections needing shell values (`gh --jq` takes no `--arg`) and endpoint quoting:
[`references/jq-projections.md`](references/jq-projections.md).

## Stack topology vs live pull-request state

- Treat `gh stack view --json` as topology and membership data; its `branches[].head` comes from persisted local stack
  state and can lag the remote pull-request head.
- Resolve each pull request’s live `headRefOid` with `gh pr view <number> --json headRefOid` immediately before CI or
  merge gates; never substitute `branches[].head`.
- Local stack state lists only locally tracked stacks: a stack created on GitHub reads "not in a stack". Before any
  stack gate or base retarget, import it with `gh stack checkout <pr-url>` (queries GitHub when the PR is untracked).
- Native stack members' bases are locked: `gh pr edit --base` fails `Cannot change the base branch because the pull
  request is part of a stack`. Never retry it or fall back to REST; use `gh stack` commands (`merge`, `sync`).

- After a partial stack merge, fetch the child's live base and head before another stack rebase. Verify the
  expected new parent is an ancestor and compare saved vs fetched child ranges with
  `git range-diff <old-parent>..<old-tip> <new-parent>..<new-tip>`. Require nonempty, merge-free ranges and
  only ordered one-to-one `=` matches; exit status alone proves nothing.
- If equivalent across all remaining layers, skip rebase and push. To align locally, require a clean tree,
  unchanged remote and a branch not checked out in any worktree.
  Run `git update-ref refs/heads/<child> <new-tip> <old-tip>` and verify.
  Any failed guard or mismatch → stop and inspect the stack; never overwrite local work.
- **Before stack replay or sync**, fetch trunk and verify the imported base against
  `git merge-base --all <trunk> <tip>`. Require one fork and compare ordered replay IDs with
  `git rev-list --reverse <trunk>..<tip>` restricted to verified open layers (exclude squash-landed parents).
  Extra, missing or uncertain commits → stop; abort any active replay and verify saved heads.
  Correct the stack boundary before retrying as a unit; for one open layer, use its verified fork.

## Step 3: Canonical surface for GitHub writes

Route all GitHub write operations (PR create/edit, review comments, inline replies, issue comments, thread state
changes) through this skill. Build JSON bodies with `jq -n`, never heredocs. Review `comments[]` take line anchors only
— off-diff findings go in the review body (file-level exists only on the single-comment endpoint). **Important:** check
for the acting user's PENDING review (`GET /pulls/{n}/reviews`, `state == PENDING`) before any thread reply — GraphQL
joins that draft invisibly, REST `/replies` 422s; resolve a thread only after its reply is visible, never in the same
chained command. REST `/replies` 422 `one pending review` → **Important:** stop and ask the user to submit or discard
their draft, or to approve adding the replies to it; then reply in every thread. Never submit or delete the draft
yourself; never react without an in-thread reply; never move thread answers to an issue comment (issue comments carry
non-thread findings only). Resolve repo names from the API, not URLs. Use the reactions API for emoji responses. Full
API surface rules, endpoint gotchas, and pending-review guards:
[`references/github-api-surfaces.md`](references/github-api-surfaces.md).

**Read-modify-write of a PR/issue body: gate the write on the read.** Run from the repo or pass
`-R owner/repo`. PATCH only when the read exits 0, the captured file is non-empty (`test -s`), and every substring
being replaced is present (`command grep -qF`); any gate fails → stop, never write. Re-fetch after the write. (Run
outside the repo, the read fails `not a git repository` yet `> file` leaves it empty, and `-F body=@file` blanks the
body.) Blanked body → restore the prior revision from GraphQL `userContentEdits`; gated sequence and recovery query:
[`references/github-api-surfaces.md`](references/github-api-surfaces.md).

**A write that cites a returned identifier waits for the call that returns it.** A cross-link, supersede comment, or
close comment naming a new PR/issue number, comment id, or run id goes in a later tool call than the create —
never in the same parallel batch or a backgrounded chain. Read the value from the create's stdout, then compose.
(Composed early, the number is extrapolated from the last one seen; PRs and issues share one sequence, so the guess
lands on the wrong item.)

**HARD RULE — outbound comment bodies are terse: the point, then the footer.** Covers every comment surface posted for
the user: review bodies, inline comments, replies, PR/issue conversation comments (PR/issue descriptions follow their
owning skill's template). Callers (`wk-pr-review`, `wk-self-review`, `wk-pr-resolve`) inherit it — stricter, never
looser. Voice per [`wk-tone`](../tone/README.md).

- First line is the verdict, answer, ask, or finding; nothing precedes it. Top-level bodies default to one line; add
  one short sentence only per point with nowhere else to live.
- Never: pointers to what GitHub shows beside the body (inline threads, diff, CI); evaluative filler ("looks right",
  "solid", "nice work"); process notes (review depth, tools run, what was checked and found fine, bot-thread
  bookkeeping) → tell the user in the terminal instead.
- Inline shape: `**<severity>:** <what is wrong, with a code ref>. <ask or fix>?` — only what the one finding needs.
- Before posting, drop every sentence that only describes what the agent did.

## Step 4: Outbound message footer

**HARD RULE:** Every agent-authored outbound body (GitHub, Jira, Slack, docs) must end with the canonical footer
verbatim. Paste the literal block at render time — never hand-write or paraphrase. The commit-message footer is a
DIFFERENT string; never ship it on an outbound body.

```
---
<sup>Generated using [wk-skills](https://github.com/whizzzkid/skills/tree/main@%7B<UTC>%7D) and multiple agents/models. DM me your feedback.</sup>
```

Pin `<UTC>` to render-time (`date -u +%Y-%m-%dT%H:%M:%SZ`). Run the pre-emit gate on every body before posting, with
its patterns copied verbatim or taken from the rendered-footer variable — never a fragment retyped from memory (a
mistyped pattern reads 0 and fakes "footer absent" on a correct body). Full
placement rules, scope, pre-emit gate bash, and exceptions:
[`references/footer-gate-details.md`](references/footer-gate-details.md).

## CI Status and Merge Readiness

`statusCheckRollup` is a heterogeneous union — inspect both `.status`/`.conclusion` (CheckRun) and `.state` (Status).
`BLOCKED` with green checks → compare ruleset `required_status_checks` against rollup names. Full rollup union rules,
superseded-run handling, `--json` schema differences, BLOCKED diagnosis, and workflow-run gate:
[`references/status-check-rollup.md`](references/status-check-rollup.md).

- **A watch's exit status is not the CI verdict in either direction.** Exit 0 from `gh pr checks --watch` is not proof
  of green; non-zero from `gh run watch --exit-status` or `gh pr checks --watch` is not proof of red. (rc 1 also
  covers API, network, and lookup errors — `failed to get run: HTTP 404` exits 1 — so "run failed" and "watch
  errored" share a code.)
  - Keep the watch's stderr; never discard it with `2>/dev/null`.
  - After any exit, re-query terminal state before acting: the full rollup for a PR, or
    `gh run view <id> --json status,conclusion` for a run. `status != "completed"` → re-watch; only a completed,
    non-passing `conclusion` is red.
  - Resolve the run id from the pushed SHA (`gh run list --commit <sha> --json databaseId,status,conclusion`), never
    from "latest run".
- **Important — a hand-rolled `gh` poll proves every poll parsed; never a silent "still running".** Covers every
  background watch loop, `until`/`while` alike. (Error text that falls into a catch-all wait arm spins the loop to its
  time limit while CI is long green.)
  - Capture `gh` alone and exit non-zero on its failure or empty output:
    `out=$(gh ...) || { echo "poll $n: gh rc=$?" >&2; exit 2; }; [[ -n "$out" ]] || exit 2`.
  - The keep-waiting `case` arm names the expected non-terminal values only (`QUEUED|IN_PROGRESS|PENDING`), anchored
    on the expected head SHA prefix when the output carries it; `*)` prints the value and exits non-zero.
  - Under `bash -c '...'`, pass the `--jq` filter as a positional arg, never inline with escaped quotes; print the
    first poll and read it before trusting the watch.

**HARD RULE — a "this can't block merge" claim cites the required-status list.** Before asserting a check, status, or
red build is advisory (in a PR body, code comment, or design rationale), read both required-status sources for the
target branch and cite the contexts. Pipeline config is not evidence: a CI provider's own build status can be required
with no notify step in the pipeline. (Required statuses live in branch rules, not in the pipeline.)

```bash
gh api "repos/{owner}/{repo}/rules/branches/{branch}" \
  --jq '[.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context]'
gh api "repos/{owner}/{repo}/branches/{branch}/protection/required_status_checks" --jq '.contexts'  # 404 = no classic rule
```

**A claim about how GitHub behaves cites a loaded reference or a probe, never memory.** Before telling the user what a
keyword, event, or API does, grep the active skills' `references/` for the topic and quote the matching rule. Nothing
covers it and no cheap probe exists → label the claim "unverified" and give the post-event check. Cite only a field
that covers the case: `closingIssuesReferences` lists issues only, so an empty list proves nothing about a PR target.
A closing keyword's effect on a PR shows as a `ClosedEvent` whose `closer` is the merging PR (a manual close leaves
`closer` null). (Remembered platform behavior goes stale; the references hold the field-verified corrections.)

**HARD RULE — a force-push is never a history purge.** Before telling the user old commits will be gone from a GitHub
repo (going public, scrubbing a leak), probe what a push cannot rewrite: `git ls-remote origin 'refs/pull/*'` and
`gh api "repos/{owner}/{repo}/forks" --jq length`. Any PR ref or fork → old commits stay fetchable by SHA, from the PR
page, and in forks; offer only a fresh single-commit repo (rename the old one to free the URL) or a GitHub Support
purge request. Rotate a leaked secret first either way. (GitHub marks `refs/pull/*` read-only; a push rewrites
branches only.)

## Retrying transient API failures

- **Gate the retry on `gh`'s own status and non-empty output, never a downstream filter's.** Capture first, filter
  after (a pipeline's status is its last stage — `grep -v` succeeds on error text, so a failure reads as success):

  ```bash
  for attempt in 1 2 3 4; do
    out=$(gh api "$endpoint" 2>/dev/null) && [[ -n "$out" ]] && break
    sleep $((attempt * 15))
  done
  [[ -n "$out" ]] || { echo "gh failed after retries" >&2; exit 1; }
  printf '%s\n' "$out" | command grep -v hint
  ```

- Back off ≥15s between attempts (transient TLS/dial timeouts cluster). Writes never retry blindly — re-query server
  state first, per [`references/github-api-surfaces.md`](references/github-api-surfaces.md).

## Canonical download path

[`references/canonical-download-path.md`](references/canonical-download-path.md).

## Post-Completion

Invoke `wk-learn gh`.
