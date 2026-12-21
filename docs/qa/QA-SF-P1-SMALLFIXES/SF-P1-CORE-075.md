---
issue_id: "SF-P1-CORE-075"
name: forgetOrder leaves food rating cache stale
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### The dev delete route removes an order's ratings by DB cascade, so `foods.rating_count` and `rating_average` keep counting the deleted review.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Data correctness of the new test clean-up (reported under CORE for now; the manager confirms the module).
> - **Observation:** `DevForgetController.php:14` runs `Order::where('code', $code)->delete()`. Lines, payments and `food_ratings` go by the database cascade (`2026_12_01_100000_add_order_pickup_and_food_ratings.php:36`), which fires no model event. The food's cached `rating_count` and `rating_average` are only recomputed by `Food::refreshRating()` (`Food.php:49`), called from `RatingController.php:47` and `Moderation.php:70`, never here. After `orders_flow_test` saves a rating and tears down, the food still shows one extra rating and the old average (menu sort by rating, food card, admin food list). Each run adds one more, so the stated goal "leaves no order or review behind" (`advance_order.dart:39-42`, commit message) is not met, and repeated runs drift the dev database. The new Pest test (`DevAdvanceHttpTest.php:80-92`) checks the rating row is gone but not the food's cached numbers, so it passes.
> - **Evidence:** Static: the call graph above (grep `refreshRating` finds only two callers). Reproduce: `FoodRating::factory()->forItem(...)->create()` then `$food->refreshRating()`, DELETE `/dev/orders/{code}`, reload the food: `rating_count` is still 1. Not run as a live repro (no source edits allowed to this review; the Pest test above lacks the assertion).
> - **Root Cause:** The route deletes through SQL cascade and skips the one place that maintains the denormalised rating cache.
> - **Impact:** Medium: dev-database pollution persists (food rating figures wrong after every integration run), the clean-up claim is false, and the footage/demo recordings or later ratings tests that read averages can see wrong numbers. Dev/testing only.
> - **Action Items:**
>   - [ ] `Backend`: In `DevForgetController`, collect the order's rated `food_id`s first, delete in a transaction, then call `refreshRating()` on each food (lock as `RatingController` does). Add to the Pest test: food `rating_count` and `rating_average` return to their old values after the delete.
>   - [ ] `Frontend`: None

## History
**Re-audit 2026-12-22 (24301e6):** Closed. `DevForgetController.php:16-28` collects the rated `food_id`s, deletes in one transaction and calls `refreshRating()` (withTrashed). `DevAdvanceHttpTest.php:81-95` now asserts `rating_count` 1 -> 0. Decision: auditor re-check of the fix; commit 24301e6; Pest 33 passed in sffix-app-1. Not tested: rating_average value (count only), live Flutter run.
