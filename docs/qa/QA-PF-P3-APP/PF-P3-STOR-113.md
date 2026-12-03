---
issue_id: "PF-P3-STOR-113"
name: Static analysis and unit tests
type: Verification
status: Closed
module: "STOR"
---
### flutter analyze, widgetbook analyze and the full test suite are clean.
> [!check]  Detailed Verification
> - **Test Case:** flutter analyze in app/, flutter analyze in app/widgetbook, flutter test in app/.
> - **Result:** analyze: No issues found (both). flutter test: 1385 passed, 0 failed. (A scratch log from an earlier run showed one failure in merchant_orders_screen_test 'one primary action per status', caused by the taller chip row; the test now uses a 360x1000 viewport and passes.)
> - **Conclusion:** Green.
