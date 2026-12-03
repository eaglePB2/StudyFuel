---
issue_id: "PF-P3-STOR-011"
name: is_open_now everywhere
type: Verification
status: Closed
severity: -
module: "STOR"
---
### is_open_now is hours-open AND NOT paused in every place it is computed, and MerchantSummary carries is_paused and paused_until.
> [!check]  Detailed Verification
> - **Test Case:** grep isOpen, is_open_now and OpeningHours:: across app and routes: the only computation is MerchantBrowse.php:44, reached by merchant list, merchant detail, food detail, quote and the Store resource (MerchantController, FoodController, CheckoutQuoter:27, PartnerStoreController:94). MerchantResource extends MerchantSummaryResource. MerchantPausedTest.php:9-43 and the edited Browse tests.
> - **Result:** Pass: list, detail and food merchant show is_open_now false, is_paused true, paused_until in Asia/Kuala_Lumpur ISO; open shops sort before paused; expired pause returns to open. No other open/closed computation exists (carts are client side; ordering uses the quoter).
> - **Conclusion:** Contract Browse section implemented.
