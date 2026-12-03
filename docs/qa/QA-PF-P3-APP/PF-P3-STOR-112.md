---
issue_id: "PF-P3-STOR-112"
name: Integration test sanity
type: Verification
status: Closed
module: "STOR"
---
### The integration test compiles and restores the seed in a finally.
> [!check]  Detailed Verification
> - **Test Case:** Read partner_store_flow_test.dart and ran flutter analyze (it covers integration_test/). Did NOT run it on an emulator: the backend is not merged.
> - **Result:** No analyzer issues. The flow logs in as the seeded merchant, edits the description, adds a break to a day, pauses 15 minutes from the Store tab, checks the chip, resumes, and restores description, hours and pause in a finally. Restore gaps are logged as PF-P3-STOR-105.
> - **Conclusion:** Sound structure; unrun.
