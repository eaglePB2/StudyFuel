---
issue_id: "QA-SF-P1-APP-05"
name: Analyze and tests green
type: Verification
status: Closed
module: "CORE"
---
### SF-P1-CORE-005: flutter analyze and flutter test are clean for the app and Widgetbook.
> [!check]  Detailed Verification
> - **Test Case:** Ran `flutter analyze` in app/ and app/widgetbook, and `flutter test` in app/.
> - **Result:** app: No issues found. widgetbook: No issues found. flutter test: 200 passed, 0 failed (widget tests for the components, contrast_test, router_test, api_client_test, theme_test, dev_role_picker_test).
> - **Conclusion:** Meets the P1 testing acceptance.
