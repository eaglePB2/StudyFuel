---
issue_id: "QA-PF-P4-DASH-103"
name: Integration test not yet run
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### partner_sales_flow_test.dart is written but has not been run against a real API.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap, Low
> - **Observation:** app/integration_test/partner_sales_flow_test.dart was not run (API not merged; brief forbids emulator runs). Widget tests use a fake repository, so the real JSON shapes, bearer header, byte download and BOM are unproven end to end.
> - **Root Cause:** Backend PF-P4 not merged.
> - **Impact:** Contract drift (e.g. field names, 429 on bytes response) would only show on the emulator.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: After the API merges, run the flow on an emulator and attach the result to this report.
