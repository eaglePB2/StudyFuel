---
issue_id: "PF-P3-STOR-005"
name: Throttle only checked as middleware name
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### The 30/30/20 throttles are tested only by looking for the middleware name, and PATCH, hours and pause share one 30/min bucket.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage and contract wording (Should-fix, non-blocking)
> - **Observation:** StoreTest.php:51-61 asserts throttle:partner-store-write and throttle:partner-store-image are on the routes; no test sends more than the limit. Probe: 30 PATCH calls returned 200 and the 31st 429 (limit works), and POST /pause was 429 right after, so the three write endpoints share one bucket (AppServiceProvider.php:53-54, same pattern as partner-menu-write).
> - **Root Cause:** One named limiter for three routes, and the contract says 'throttled 30/min per user' on each.
> - **Impact:** A stall that edits hours and profile heavily could get 429 when pausing, which is the urgent action. Unlikely at 30 per minute.
> - **Action Items:**
>   - [ ] `Backend`: Either confirm shared bucket as intended and note it in the contract, or give pause its own limiter. Add one behavioural 429 test.
>   - [ ] `Frontend`: None
