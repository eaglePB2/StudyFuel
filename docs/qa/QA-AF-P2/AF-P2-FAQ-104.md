---
issue_id: "AF-P2-FAQ-104"
name: FAQ admin and public API
type: Verification
status: Closed
module: "FAQ"
---
### FAQ guards, ordering and GET /v1/faq match the spec.
> [!check]  Detailed Verification
> - **Test Case:** Read Faq.php, FaqActions.php, FaqController.php, migration; FaqAdminTest.php, FaqApiTest.php.
> - **Result:** Category with entries cannot be deleted (service plus FK restrict); move up/down renumbers 1..n; all writes audited; seed is idempotent. GET /v1/faq: public, throttle:60,1, published entries only, empty categories dropped, Cache-Control public, max-age=300, two queries.
> - **Conclusion:** Spec points met. Drag-and-drop and preview deliberately skipped (spec allows).
