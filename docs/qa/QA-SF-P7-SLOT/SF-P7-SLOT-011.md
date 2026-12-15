---
issue_id: "SF-P7-SLOT-011"
name: Grid, time zone and quote queries
type: Verification
status: Closed
module: "SLOT"
---
### Grid, time zone and quote queries behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** Grid rules (first boundary >= now+prep, last <= closing, break skipped, none when closed/paused/closing_soon/inactive) and time zone.
> - **Result:** PickupSlots.php:21-57 uses config('studyfuel.timezone'); no +08:00 in backend/app; DB stores UTC (`->utc()`, :68, :89). Pest PickupSlots (grid, capacity, create, capture, partner, seeder): 45 passed, 138 assertions, time frozen with freezeAt. Quote adds one grouped query (:88); hours already loaded, no N+1.
> - **Conclusion:** Correct.
