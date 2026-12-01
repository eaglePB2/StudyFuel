---
issue_id: "SF-P5-FOOD-001"
name: Rating lock and concurrency untested
type: Wishlist
status: Open
severity: Low
module: "FOOD"
---
### The food row lock that serialises rating writes has no test.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** backend/app/Http/Controllers/Orders/RatingController.php:40 takes lockForUpdate on the food, then upserts and recomputes (lines 42-49). The logic is correct by reading (lock first, recompute from DB, hidden_at excluded) and RatingTest.php covers sequential recompute and hidden rows, but nothing fails if the lock line is deleted. The order status is read before the transaction (line 34); statuses never move backwards, so that is safe.
> - **Root Cause:** Pest runs one connection; a race cannot be asserted easily.
> - **Impact:** Low: a refactor could drop the lock silently and let two simultaneous ratings leave a stale average.
> - **Action Items:**
>   - [ ] `Backend`: Optional: assert via DB::listen that a 'for update' query on foods runs; keep the code comment as the guard.
>   - [ ] `Frontend`: None
