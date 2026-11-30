---
issue_id: "SF-P3-FOOD-002"
name: Whole-number rating serialises as int
type: Wishlist
status: Open
severity: Low
module: "FOOD"
---
### A food rated exactly 3.0 is sent as JSON 3, which a Dart client casting to double would reject.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** API contract / client safety
> - **Observation:** FoodSummaryResource casts the average to float (backend/app/Http/Resources/FoodSummaryResource.php:28) but json_encode drops the fraction, so rating.average is `3`, not `3.0`. tests/Feature/Browse/FoodsTest.php:36-37 only uses toEqual for this case. Reported deviation, judged here: acceptable.
> - **Root Cause:** JSON has one number type; the contract example only shows 4.5 and does not warn that integers occur.
> - **Impact:** Flutter jsonDecode yields int for `3`, so a strict `(x as double)` throws at runtime for exactly-integer averages; `(x as num).toDouble()` is safe.
> - **Action Items:**
>   - [ ] `Backend`: Add one line to docs/api/browse-v1.md (numbers may arrive as integers), or send JSON_PRESERVE_ZERO_FRACTION.
>   - [ ] `Frontend`: Parse with `(x as num).toDouble()` in the P3 model and add a decoding test with average 3.
