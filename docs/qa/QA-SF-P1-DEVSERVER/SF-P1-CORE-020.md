---
issue_id: "SF-P1-CORE-020"
name: Browse flow passes end to end
type: Verification
status: Closed
module: "CORE"
---
### browse_flow_test.dart passed in 2 of 3 runs across home, merchant, food details and search against the real backend.
> [!check]  Detailed Verification
> - **Test Case:** flutter test integration_test/browse_flow_test.dart -d emulator-5554, runs 1 and 3 (92 s and 103 s wall clock including Gradle).
> - **Result:** All tests passed: open merchants, Open/Closed badges, merchant details, Sold out, food details, back navigation, search kopi = 5 results, noodles tag filter, ghost = No food found. Run 2 failed in registration, not browse (SF-P1-CORE-014).
> - **Conclusion:** Browse assertions are sound; reliability is gated by SF-P1-CORE-013 and SF-P1-CORE-014.
