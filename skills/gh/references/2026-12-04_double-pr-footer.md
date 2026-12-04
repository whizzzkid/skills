---
class: principle
---

# The canonical footer replaces a host attribution line; one attribution line per body

**Rule** — When the host injects an attribution line for PR descriptions, the canonical Step 4 footer replaces it;
never ship both. The pre-emit gate counts attribution lines (`generated with` / `generated using`, case-insensitive)
and rejects a body with more than one.

**Why** — A PR description shipped with the canonical footer followed by the host's attribution line, and the user
flagged the duplicate. The skill said the host line "is not the comment footer", which reads as "both may appear"; it
never said the footer *replaces* it. The gate checked that the canonical footer was present and that the commit-trailer
variant was absent, but a host line with different wording passed both checks. A count catches any second attribution
line, whatever its wording.

**Where** — `SKILL.md` → opening HARD RULE bullets (host-line bullet); `references/footer-gate-details.md` → Pre-Emit
Gate (count line) and Commit-Message Footer section (dropped the stale "PR-body trailers" allowance for the commit
trailer).
