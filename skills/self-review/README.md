# wk-self-review

> Post inline self-review comments on your own PR to document design decisions for human reviewers.

**Version:** `2026.12.04-224623`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-self-review` or "self-review this PR" |
| Model-invocable | automatic: invoked by [`wk-pr`](../pr/README.md) before its CI poll |

## How It Works

```mermaid
sequenceDiagram
    participant A as Agent
    participant GH as GitHub API
    participant U as User

    A->>A: Pre-flight POST permission (every mode)
    A->>GH: gh pr view + gh pr diff
    A->>A: Read all changed files in full
    A->>GH: Fetch existing self-review threads (GraphQL)
    A->>A: Deduplicate against prior comments
    A->>A: Parallel-path completeness audit
    A->>A: Verify code-comment claim accuracy
    A->>U: Present numbered proposed comments
    A->>GH: POST /pulls/{n}/reviews (event COMMENT)
    GH-->>U: Review posted — visible to reviewers at once
```

## Noteworthy

- **HARD RULE: one submitted `COMMENT` review, never pending** — comments go through `/pulls/{n}/reviews` with
  `"event": "COMMENT"`, so the notes arrive as a single review that reviewers see at once. A pending draft is
  invisible to reviewers and leaves the user a submit chore. Never use the raw `/comments` endpoint, which scatters
  the notes as separate comments.
- Omitting `event` leaves a pending draft, and `"event": "PENDING"` is **not** a valid enum value (HTTP 422). A
  leftover pending self-review from an earlier run is folded into the next `COMMENT` review, then deleted.
- **Step 0.5 POST-permission preflight** runs before context gathering in every mode, auto mode
  included — a classifier denial is surfaced up front, not after the payload is built.
- **Payload edits and the POST never share a parallel batch** — the POST reads the payload file, so the last
  Edit/Write lands in one turn and the POST runs in the next.
- **Step 2.5 deduplication** is mandatory on multi-round PRs — prior self-review threads are
  fetched and checked for topical overlap before proposing new comments to avoid restating
  rationale that's already on the PR.
- **Step 2.6 parallel-path audit** checks sibling files and sibling code paths for the same
  fix class (credential redaction, input validation, error handling) — a bug class rarely
  exists in a single location.
- **Step 2.7 comment-accuracy check** verifies that inline code comments make claims that are
  still true after the PR's changes; stale comments are fixed in-branch, not noted as review
  comments.
- **Markdown previews are clickable links** — code-format the path label, never
  the URL; the final payload rejects backtick-wrapped URLs before POST.
- Signal over noise: design decisions, security-sensitive paths, and behavioral gotchas merit
  comments; formatting fixes and obvious renames do not.
- **Architecture changes escalate to [`wk-arch-review`](../arch-review/README.md):** Step 2 detects
  diffs that introduce/alter architecture (design docs, new services/datastores/IaC, trust-boundary
  or API/contract changes, ownership-reshaping migrations), reads the recorded verdict rather than
  dispatching a second run, and seeds self-review context — a rationale note plus inline comments on the flagged SPOFs and risky assumptions.
