---
issue_id: "SF-P4-CHKO-124"
name: OrderCapture refactor preserves behaviour
type: Verification
status: Closed
module: "CHKO"
---
### git diff of OrderController::capture against OrderCapture.php.
> [!check]  Detailed Verification
> - **Test Case:** Same three steps in the same order: lock order, expireIfDue, paid-or-later early return, not-payable/expired answers, captured skip, merchant lock via slotGone then foods in id order and visibility and stock re-check, gateway call, own commit of capture_id, final locked step with clamped stock. Only differences: userId is optional (null for the verified webhook), the payment is read through the same eager-loaded find, and the controller wraps an Order in OrderResource. The 1509 passing full Pest run (reported by the builder) includes the PayPal/fake capture tests. No unused imports left in OrderController.
> - **Result:** slotGone moved intact (Merchant lockForUpdate then PickupSlots::isFull).
> - **Conclusion:** Behaviour-preserving for PayPal and fake.
