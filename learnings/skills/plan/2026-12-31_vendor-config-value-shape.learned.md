---
skill: wk-plan
date: 2026-12-31
type: gap
severity: medium
verified-against-source: yes
---

Confirm a vendor's accepted value shape before fixing a config contract in code, specs, and docs.

**What happened:** A plan settled on a feature-flag JSON variable holding a top-level array. The code, specs, docs,
decision record, and PR text were all written for that shape. When the user entered the value, the vendor UI rejected
it: JSON variables accept only an object at the top level. Every layer of the stack then had to be changed.

**Root cause:** The plan treated the value shape as an internal choice. The vendor's own validation rule was never
looked up or tried, and the test helper stubbed the reader, so no test could show the mismatch.

**Suggested fix:** When a plan puts a contract inside a third-party system (flag variable, dashboard field, webhook
payload), cite the vendor's documented shape limits, or have the exact value saved once in a non-production
environment, before writing code against it. Default to an object with a named key, which also leaves room for later
fields.
