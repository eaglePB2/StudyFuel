---
issue_id: "PF-P3-STOR-010"
name: Pause semantics
type: Verification
status: Closed
severity: -
module: "STOR"
---
### Pause sets, replaces, expires and resumes as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** StorePauseRequest.php:13, PartnerStoreController.php:70-85, Merchant.php:24-33, StoreTest.php:276-329, plus the expiry cases in MerchantPausedTest.php.
> - **Result:** Pass: 15/30/60 and null accepted; 0, 10, 120, '30', 'x', [15], true and a missing key give 422; pausing again replaces; timed pause stops counting after expiry (is_paused false, paused_until null) with no job; DELETE resumes and is a 200 no-op when not paused. Only gap: empty string (wishlist 001).
> - **Conclusion:** Contract Pause sections implemented.
