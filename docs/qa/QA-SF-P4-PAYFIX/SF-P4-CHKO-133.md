---
issue_id: "SF-P4-CHKO-133"
name: Minimum charge checked up front
type: Verification
status: Closed
module: "CHKO"
---
### OrderController::create refuses a total below the gateway minimum before cancelling or creating anything.
> [!check]  Detailed Verification
> - **Test Case:** OrderController.php:59-62 runs after can_order and before the user lock and cancel; StripeGateway.php:85 reads config services.stripe.min_amount_sen (default 200, config/services.php:43); PayPal and fake return 0; tests: refused at 150 with pending order untouched and no Stripe create, accepted at exactly 200, config override to 500 (run by the task session).
> - **Result:** 422 amount_too_small with minimum_sen and quote; ApiError.php message present. 200 sen matches Stripe's MYR 2.00 minimum per the cited docs page (not re-fetched in this audit).
> - **Conclusion:** Meets CHKO-119. Client text is missing: see SF-P4-CHKO-127.
