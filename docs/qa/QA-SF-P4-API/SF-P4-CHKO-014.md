---
issue_id: "SF-P4-CHKO-014"
name: Cancel, show and lazy expiry
type: Verification
status: Closed
module: "CHKO"
---
### Cancel and show follow the contract and expiry is applied on every touch.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/CancelAndShowTest.php (8 tests); Order.php expireIfDue read.
> - **Result:** Pending to cancelled 200; cancelled again 200; paid/failed/expired give 422 order_not_payable; an overdue pending order reads and cancels as expired and the status is saved; expiry is strictly after expires_at; paid orders never expire.
> - **Conclusion:** Meets cancel, show and the expiry rule.
