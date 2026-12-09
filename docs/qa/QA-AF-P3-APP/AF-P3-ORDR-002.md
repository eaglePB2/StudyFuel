---
issue_id: "AF-P3-ORDR-002"
name: Refunded without refund shows no notice
type: Wishlist
status: Open
severity: Medium
module: "ORDR"
---
### A refunded order whose `refund` is null or malformed shows no notice, or fails to load.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness
> - **Observation:** app/lib/features/orders/order_details_body.dart:101 renders the notice only when `refund != null`, and line 133 also hides the Progress section when refunded, so a refunded order with no `refund` object shows just the badge. app/lib/features/orders/data/order_refund.dart:9-12: `refund: {"reason": "x"}` (no `at`) throws, which fails the whole order detail or list page; the same throw happens when `at` is not a valid ISO string. Only a missing or null `refund` is handled. No test covers either case.
> - **Root Cause:** Strict `req` on `at`, no fallback for the status/refund mismatch.
> - **Impact:** Low likelihood (the API contract always sends both). If it slips, the student sees a Refunded badge with no explanation, or an error screen instead of the order.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: When status is refunded and refund is null show "Refunded" without a date; decide whether a bad `at` should drop the notice instead of throwing; add tests for both.
