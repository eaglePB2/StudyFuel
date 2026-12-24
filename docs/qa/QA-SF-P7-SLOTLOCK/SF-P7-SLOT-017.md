---
issue_id: "SF-P7-SLOT-017"
name: "Lock order and gateway window"
type: "Verification"
status: "Closed"
module: "SLOT"
github_issue: "None"
---
# Lock order is unchanged and no merchant FOR UPDATE spans the gateway call.

**Test case:** Read the create path (OrderController.php:65-97) and capture (OrderCapture.php:40-100, 176). Grep for merchant locks in backend/app.

**Result:** Create: user lock (:65), cancel of other pending orders, merchant NO KEY UPDATE (:73), order and items insert, then the gateway call (:92). Capture: order lock, merchant FOR UPDATE inside slotGone (:176), foods lock, transaction ends before `$gateway->capture`. So the order is user, order, merchant, foods in both paths, with no cycle. The only FOR UPDATE on merchants is in the capture transaction, which has no network call. FOR UPDATE conflicts with FOR NO KEY UPDATE, so create and capture still exclude each other. ADR 0008 Concurrency bullet matches the code.

**Conclusion:** Correct. A slotted capture for the stall may wait for an in-flight slotted create (one gateway round trip); that is the intended exclusion.
