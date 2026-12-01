---
issue_id: "SF-P5-FOOD-002"
name: Rating upsert and average recompute
type: Verification
status: Closed
module: "FOOD"
---
### PUT /order-items/{id}/rating upserts one row per line and recomputes the food average excluding hidden ratings.
> [!check]  Detailed Verification
> - **Test Case:** RatingController.php:39-52 and RatingTest.php: create, replace (one row), comment trim / empty to null / 500 chars counted as characters / NUL byte rejected, user_id and food_id taken from the item not the body, stars 0/6/4.5/'4.5'/text/bool/array rejected, 4.67 rounding, edit lowers average, hidden ratings excluded (0/0 when all hidden), two foods kept apart, always 200. DB CHECKs back stars 1-5 and comment length.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
