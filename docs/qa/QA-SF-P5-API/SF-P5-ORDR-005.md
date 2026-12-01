---
issue_id: "SF-P5-ORDR-005"
name: Order detail shape token and times
type: Verification
status: Closed
module: "ORDR"
---
### Detail carries items[].id, rating, pickup_token only while active, status_times and can_rate.
> [!check]  Detailed Verification
> - **Test Case:** backend/app/Http/Resources/OrderResource.php:26-47 with backend/tests/Feature/Orders/OrderDetailTest.php and the updated CreateOrderTest: pickup_token null for collected and unpaid, present for paid/preparing/ready; status_times has the four keys, null when not reached; can_rate true only for collected; ready_at estimate unchanged; items.rating eager loaded in find() and store().
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
