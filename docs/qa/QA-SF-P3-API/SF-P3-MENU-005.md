---
issue_id: "SF-P3-MENU-005"
name: Weak spots in three tests
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### The rewritten RoleTest no longer proves there are no extra student or admin accounts, and two other assertions cannot fail.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** backend/tests/Feature/RoleTest.php:39-52 now looks up accounts by email and dropped the old User::count() and per-role count checks. Extra merchants justify loosening the merchant side, but student and admin could still be asserted as exactly 1 each and merchant as exactly 5. backend/tests/Feature/Browse/MerchantsTest.php:112 asserts the fixture's image_path is not null (restates the setup). backend/tests/Feature/Browse/SeederTest.php:28 compares MerchantHour::count() with a distinct (merchant_id, weekday) count, which the unique index already guarantees.
> - **Root Cause:** The necessary RoleTest change was done by loosening rather than re-scoping the per-role assertion; the other two are leftover checks.
> - **Impact:** Mild: a regression in seeded role counts or a dropped unique index would be less visible. No other test name claims more than its body asserts (all 202 checked).
> - **Action Items:**
>   - [ ] `Backend`: Add student and admin count 1 and merchant count 5 to RoleTest; drop MerchantsTest.php:112; replace SeederTest.php:28 with an exact row-count expectation.
>   - [ ] `Frontend`: None
