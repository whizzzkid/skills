# wk-gh

> Use for all GitHub CLI (`gh`) operations, PR/issue writes, review threads, CI status verification, and failure
> triage. Enforces optional `$GITHUB_ORG` scoping, token precedence, gated body edits, pending-review checks, live JSON
> CI verification, and canonical outbound footers.

**Version:** `2026.12.19-064804`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | no (auto-activated by agent) |
| Model-invocable | automatic on any `gh` CLI command, GitHub PR/issue write, review comment, or CI check/triage |

## How It Works

```mermaid
flowchart TD
    A[gh operation] --> B[Check token precedence &<br/>optional $GITHUB_ORG scope]
    B --> C{Operation type}
    C -->|Write / Comment| D[Check PENDING reviews<br/>Gate read-modify-write<br/>Wait for created IDs]
    D --> E[Apply wk-tone + terse body<br/>+ canonical UTC footer]
    C -->|CI Status / Merge| F[Verify live terminal JSON<br/>& branch ruleset contexts]
    F -->|Red / Blocked| G[Triage: branch currency →<br/>job logs → infra vs code]
    C -->|History Scrub| H[Probe refs/pull/* & forks<br/>Rotate secrets first]
```

## Key Rules

- **Optional `$GITHUB_ORG` scoping:** scopes searches and notifications when `$GITHUB_ORG` is set without blocking
  personal repos or explicit `owner/repo` targets.
- **Token precedence:** respects `GH_TOKEN`/`GITHUB_TOKEN` over keyring credentials without printing tokens, using
  `env -u GH_TOKEN -u GITHUB_TOKEN gh ...` when stored auth is needed.
- **Safe writes:** gates PR/issue body edits on read exit code + `test -s` + target substring match + post-write
  re-fetch; checks `PENDING` reviews before thread replies; waits for created PR/issue IDs before cross-linking; pairs
  terse bodies with [`wk-tone`](../tone/README.md) and the canonical UTC footer.
- **Live CI verification & triage:** never trusts `--watch` exit codes or empty `statusCheckRollup` as green; reads
  branch rulesets/protection as authoritative for merge blockers; checks branch currency first, classifies infra vs.
  code from job logs, and treats missing jobs as unwired gates.
- **History & retries:** treats force-push as non-purging when `refs/pull/*` or forks exist (rotate secrets first), and
  gates transient API retries on `gh`'s own exit status before downstream filters.
