---
issue_id: "SF-P5-FOOD-003"
name: Reviews list privacy and paging
type: Verification
status: Closed
module: "FOOD"
---
### GET /foods/{id}/reviews lists visible commented ratings with a shortened reviewer name.
> [!check]  Detailed Verification
> - **Test Case:** backend/app/Http/Controllers/Browse/ReviewController.php, ReviewResource.php, User::reviewerName (backend/app/Models/User.php:37-45) and tests/Feature/Orders/ReviewsTest.php: 'Aina binti Rahman' gives 'Aina R.', single word unchanged, email and full name never in the payload; stars-only and hidden ratings excluded; newest updated_at first; 10 per page; 404 for missing, inactive or inactive-shop food; any verified role allowed; constant query count (user:id,name eager loaded).
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
