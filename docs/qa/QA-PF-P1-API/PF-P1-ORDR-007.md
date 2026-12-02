---
issue_id: "PF-P1-ORDR-007"
name: Advance rules
type: Verification
status: Closed
module: "ORDR"
---
### Advance is forward only, never collects, stamps skipped steps, 404s before 422 and is throttled at 60/min.
> [!check]  Detailed Verification
> - **Test Case:** AdvanceTest.php: paid to preparing, paid to ready, preparing to ready give 200; a skipped step shares one timestamp; same-step, backwards, collected, paid, failed, bogus, empty, null, array, int and already-collected orders give 422 invalid_transition with no errors key; other shop, unknown and never-paid ids give 404 even with a garbage body. AccessTest.php:40-52: 61st call is 429, buckets are per user and separate from handover.
> - **Result:** PartnerOrderController.php:38-53 with Order.php:63-71: lockForUpdate, shop scope inside the locked query, null target for anything but preparing or ready. AppServiceProvider.php:44 sets 60/min per user. All pass.
> - **Conclusion:** Matches POST /partner/orders/{id}/advance.
