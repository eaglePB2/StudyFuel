---
issue_id: "PF-P3-STOR-110"
name: Student paused badge and copy
type: Verification
status: Closed
module: "STOR"
---
### Paused replaces Open/Closed on the merchant card, merchant page, food page and cart header; Add to cart is disabled; merchant_paused has copy.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_status.dart, sf_merchant_card.dart, add_to_cart_bar.dart, quote.dart, checkout_messages.dart; ran merchant_paused_test.dart, sf_status_pill_test.dart, checkout_screen_test.dart.
> - **Result:** MerchantSummary parses is_paused (default false for old answers) and paused_until with offset. Badge reads 'Paused · back at 14:30' or 'Paused'; Add to cart is disabled with a helper line and 'Stall paused'; the paused check runs before the closed check because is_open_now already includes the pause. merchant_paused maps to 'This stall has paused new orders. Try again soon.' 200% text does not overflow. Stale pages: see PF-P3-STOR-101.
> - **Conclusion:** Meets the scope.
