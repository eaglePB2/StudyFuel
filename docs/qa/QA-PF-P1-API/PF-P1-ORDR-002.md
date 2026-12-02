---
issue_id: "PF-P1-ORDR-002"
name: No concurrency test for the order lock
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### advanceLocked locks by construction, but no test proves that two simultaneous handovers or advances resolve to one success.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test
> - **Observation:** HandoverTest.php:62-68 (second handover refused) is sequential. Order.php:63-71 takes lockForUpdate and runs the guard inside the transaction, which is correct by reading.
> - **Root Cause:** Parallel DB connections are awkward under Pest and RefreshDatabase.
> - **Impact:** A regression that moved the guard outside the lock would pass the suite.
> - **Action Items:**
>   - [ ] `Backend`: Optional: assert the generated query contains 'for update' (DB::listen), or add a two-process check to the integration suite.
>   - [ ] `Frontend`: None
