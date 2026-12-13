---
issue_id: "QA-SF-P4-06"
name: Captured payment finishes paid
type: Verification
status: Closed
module: "CHKO"
---
### A charged order retries to paid with no re-check, one charge, stock clamped.
> [!check]  Detailed Verification
> - **Test Case:** Read OrderController.php:99-168; ran CaptureOrderTest (commit-failure retry with stock gone and food hidden; retry after expiry; captureCalls = 1).
> - **Result:** Pass. Step 1 skips expiry (:105-108) and the stock/visibility check (:117-119) once capture_id is set; capture_id and status Captured commit alone (:149); step 3 re-locks the order, returns the paid order if a concurrent retry finished it (:155-157), and clamps stock with max(0,..) (CHECK stock >= 0 cannot fail). Foods locked in id order in both transactions. Two concurrent first captures both reach PayPal; same request id plus ORDER_ALREADY_CAPTURED lookup makes that safe. Locks are no longer held during the PayPal call (helps SF-P4-CHKO-005).
> - **Conclusion:** Fixed for the stated failure (local commit fails after capture). Residual gaps: QA-SF-P4-01 (Bug), QA-SF-P4-03.
