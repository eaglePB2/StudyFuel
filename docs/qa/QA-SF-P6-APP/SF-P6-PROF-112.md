---
issue_id: "SF-P6-PROF-112"
name: Tests, analyze, integration
type: Verification
status: Closed
module: "PROF"
---
### Analyze is clean and 1052 tests pass; the integration test cannot run yet.
> [!check]  Detailed Verification
> - **Test Case:** Ran flutter analyze and flutter test in app/ and analyze in app/widgetbook; read the new tests and the integration test.
> - **Result:** flutter analyze: no issues (app and widgetbook). flutter test: 1052 passed, 0 failed. New tests assert real values (request bodies, session avatar_url, field errors, labels), not tautologies. Theme persistence and header refresh are covered. integration_test/profile_flow_test.dart analyzes clean but was not run: the backend P6 endpoints are not merged (known limitation, not a failure).
> - **Conclusion:** Suite is green; the edge-case coverage gap is SF-P6-PROF-104.
