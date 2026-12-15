---
issue_id: "AF-P5-SLOT-002"
name: Admin pickup column, detail and CSV
type: Verification
status: Closed
module: "SLOT"
---
### Admin pickup column, detail and CSV behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** Orders table sort, detail entry, CSV.
> - **Result:** OrderResource.php:84,107,130: campus-time text, ASAP placeholder, ascending sort puts ASAP last, CSV `Pickup at` after `Paid at`, empty for ASAP; OrdersScreenTest covers all three.
> - **Conclusion:** Correct.
