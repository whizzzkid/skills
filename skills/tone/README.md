# wk-tone

> Apply the user's personal voice (encouraging, energetic, light humor, purposeful emoji) to human-facing messages,
> format Slack `mrkdwn` drafts correctly, and enforce concise, decision-focused answer shape on agent replies.

**Version:** `2026.12.21-082123`

## Invocation

| Mode | Trigger |
|------|---------|
| User-invocable | `/wk-tone [draft or context]`, "draft a Slack message", "be brief", "make this crisper" |
| Model-invocable | automatic before posting human-facing messages (e.g. via [`wk-gh`](../gh/README.md)) and for concise replies |

## How It Works

```mermaid
flowchart TD
    A[Draft or reply] --> B{Target surface}
    B -->|Code / Commit / Log| C[Leave untouched<br/>e.g. wk-commit]
    B -->|Human message| D[Apply 5 voice traits<br/>Strip banned register<br/>Preserve safety & accuracy]
    D -->|Slack| E[Apply mrkdwn context<br/>Confirm before sending]
    D -->|GitHub / Email| F[Full sentences + Unicode emoji]
    B -->|Agent reply| G[One recommendation + fallbacks<br/>Close with gap<br/>One open decision per turn]
```

## Key Rules

- **Personal voice:** encouraging, energetic, light situational humor (never at people or in incidents), ≤2
  intent-carrying emoji, channel-matched register, and zero corporate/sycophantic phrases ("circle back", "kindly",
  "good catch"). Never tone-wash accuracy or safety warnings.
- **Slack `mrkdwn`:** distinguish API (`<url|label>`), plain paste (bare URLs), and HTML clipboard contexts; use
  `*bold*`, `_italic_`, and `:emoji: *Bold line*` instead of standard Markdown; always confirm before sending.
- **Concise answer shape:** lead with one recommendation plus trigger-gated fallbacks (no menus), close non-trivial
  fixes with the unverified gap, ask at most one open decision per turn, and never compress code, warnings,
  identifiers, or exact error messages.
- **Integration:** paired with [`wk-gh`](../gh/README.md) on outbound GitHub comments; excluded from
  [`wk-commit`](../commit/README.md) commit messages.
