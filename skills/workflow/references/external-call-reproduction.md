# External-call reproduction before a fix

- Scope reproduction and verification to authorized, repeat-safe calls. For private records, use verified IDs and
  source positions, never copies of private bodies. If replay could duplicate side effects, stop.
- Before fixing a failing external API/CLI call, reproduce locally with exact parameters and read the response body.
- Before committing, rerun the same call and confirm 2xx.
- If local reproduction is impossible, pause before commit with the exact command and success criterion.
