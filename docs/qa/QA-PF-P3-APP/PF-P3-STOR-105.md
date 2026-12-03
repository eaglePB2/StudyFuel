---
issue_id: "PF-P3-STOR-105"
name: Integration restore is incomplete
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### partner_store_flow_test.dart restores description, hours and pause in a finally, but loses a starting pause and stops at the first failing restore.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test hygiene
> - **Observation:** partner_store_flow_test.dart:155-158 runs repo.update, repo.setHours, repo.resume in order with no guard each. Case 1: the seed shop was paused when the test began; it ends resumed, not 'as found'. Case 2: if update throws (e.g. a 422), setHours and resume never run and the shop stays paused. Not run: the backend is not merged.
> - **Root Cause:** Restore is three bare awaits and always resumes.
> - **Impact:** Leaves the shared seed shop in a changed state after a failed run, which can make the next run or the Orders integration test fail.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap each restore step in its own try, and re-pause with the original minutes only if original.pause.paused.
