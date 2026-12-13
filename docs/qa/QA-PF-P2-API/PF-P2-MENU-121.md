---
issue_id: "PF-P2-MENU-121"
name: Flaky MenuAccessTest on random stock
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### MenuAccessTest "answers 404 for another shop's food and for a deleted food" can fail by chance.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Flaky test (found 2026-12-13, sweep 3 audit)
> - **Observation:** On main (1671ba7) one full serial Pest run failed tests/Feature/Partner/MenuAccessTest.php:60, dataset 'delete'; tests/Feature/Partner then passed 3 times in a row (437/437). Neither sweep touched the test. This branch's own full s3b run (1423 passed, 6099 assertions, 0 failed) did NOT reproduce it. Not reproduced by QA either; the targeted file passed (55 passed).
> - **Root Cause:** Inference, not proven: line 60 is `expect($other->fresh()->stock)->not->toBe(3)` while `$other = mkFood(mkShop())` takes its stock from `FoodFactory.php:22` `fake()->numberBetween(1, 50)`. When the random stock is 3 the assertion fails although the food was never touched. The check runs once per dataset (5 datasets), so about 2 percent per dataset and roughly 10 percent per full run, which fits a one-off failure.
> - **Impact:** A random red build that wastes triage time; no product defect.
> - **Action Items:**
>   - [ ] `Backend`: Create `$other` with a fixed stock that differs from the request body (for example `mkFood(mkShop(), ['stock' => 7])`) or assert against the original value; check other tests for `not->toBe(<small number>)` against factory randomness.
>   - [ ] `Frontend`: None
