---
issue_id: "SF-P7-SLOT-010"
name: Seeder saves the demo student repeatedly
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### `PickupSlotsDemoSeeder::student()` runs firstOrNew and save for every order.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Refactoring
> - **Observation:** PickupSlotsDemoSeeder.php:33-36 and :63-70: about 14 calls, each a query pair and save. Data is fictional (Slot Shopper, .test domain) and guarded to local/testing.
> - **Root Cause:** No caching of the student.
> - **Impact:** Dev seeder only.
> - **Action Items:**
>   - [ ] `Backend`: Fetch the student once in `run`.
>   - [ ] `Frontend`: None
