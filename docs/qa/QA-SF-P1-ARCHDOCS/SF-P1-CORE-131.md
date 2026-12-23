---
issue_id: "SF-P1-CORE-131"
name: "Use cases and flows match"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The 51 use-case ovals in 05a, 05b and 05c and the flows 08a and 08b map to real routes, screens or Filament resources.

**Test case:** Mapped each oval to a route in `api.php`, an app feature folder or a Filament resource; read the admin policies for the super-admin-only claims; checked polling, alert and slot code for the flows.

**Result:** 05a 18 ovals, 05b 18, 05c 13 plus 2 super-admin-only: all present. Only `AdminPolicy` checks `is_super_admin` (manage admins, export admin list); Partner, Student, Catalogue, Faq and AuditLog policies allow any admin, as drawn. Partner and student polls 15 s and 30 s, 15-minute slot step, ASAP default, one stall per cart, banner plus sound plus vibration alert, handover by token or typed code all exist.

**Conclusion:** Pass, except the delete sentence in SF-P1-CORE-122.
