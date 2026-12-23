---
class: principle
---

# Credential boundary validation

- **Rule:** Block new third-party credential access until the path is closed and a controlled CI test proves it.
  Automate manual security checks in the same fix, including rejection of tampered artifacts.
- **Why:** Correcting a comment or removing one variable can leave other credential sources accessible.
  A negative test without a positive control can pass because the fixture never exposed the marker.
- **Where:** Step 4 escalates the general security rule from baseline to Important for this case.
  Sweep 2.1 now checks inheritance as well as disclosure.
