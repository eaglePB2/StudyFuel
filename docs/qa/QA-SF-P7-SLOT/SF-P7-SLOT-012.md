---
issue_id: "SF-P7-SLOT-012"
name: Create path rolls back and no money moves
type: Verification
status: Closed
module: "SLOT"
---
### Create path rolls back and no money moves behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** slot_unavailable at POST /orders.
> - **Result:** OrderController.php:43-50 throws inside the transaction, so the student's other pending orders stay pending (test asserts `$mine` still pending_payment, 2 orders total); fresh quote built after rollback. Replacing own pending order in a full slot works; second student for the last place refused. Lock order student -> merchant, replaced orders freed first.
> - **Conclusion:** Correct.
