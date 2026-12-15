---
issue_id: "SF-P7-SLOT-013"
name: Capture re-check before the gateway; sweep 2 intact
type: Verification
status: Closed
module: "SLOT"
---
### Capture re-check before the gateway; sweep 2 intact behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** Capture of a slotted order.
> - **Result:** OrderController.php:142-151: capture_id returns before any check; slotGone locks merchant, tests passed-slot and full-slot (order failed, captureCalls 0, no capture_id) and a charged order finishing paid with slot full and passed. No deadlock cycle (create: user, order rows, merchant; capture: order, merchant, foods).
> - **Conclusion:** Correct.
