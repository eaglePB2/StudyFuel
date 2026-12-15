---
issue_id: "SF-P7-SLOT-007"
name: Integration test fails late evening
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### The slot integration test uses a stall closing 23:59:59, so it finds no slots from about 23:15.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test robustness
> - **Observation:** checkout_slots_flow_test.dart uses `Midnight Bites (demo)`; BrowseDemoSeeder.php:55 hours 00:00-23:59:59; with the closing-soon cutoff and prep time no slot exists late in the evening, so `Pick a time` is disabled.
> - **Root Cause:** Test depends on wall-clock time.
> - **Impact:** Flaky only in the last hour of the day.
> - **Action Items:**
>   - [ ] `Backend`: Seed a stall with a fixed wide window or skip near midnight.
>   - [ ] `Frontend`: None
