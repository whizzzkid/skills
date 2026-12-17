---
skill: wk-pr-review
date: 2026-12-17
type: pattern
severity: low
verified-against-source: n/a
---

Committed data files: grep for an in-repo writer before judging them noise or fixtures.

**What happened:** A PR added hundreds of KB of NDJSON data plus a small uploader. Grepping for any writer of the data path found none, which showed the "automated" upload still depended on a person committing a new export each cycle. That became the main review question. When the user asked for follow-up tickets, searching the tracker for the related platform epic first put the new story in the right project, and citing its key in the inline comment tied the review to the ticket.

**Root cause:** The skill has no step for data-only files that make up most of a diff. Size and generated-file counts alone don't show whether a file is a fixture, codegen output, or a manual transport.

**Suggested fix:** In Phase 1, when non-code data files make up most of the added lines, grep for their producer. No producer → raise a `question:` about whether the data belongs in git and how it gets refreshed. When the user asks for follow-up tickets, search for the related epic before creating one, and cite the new key inline.
