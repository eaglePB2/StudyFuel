---
issue_id: "PF-P3-STOR-014"
name: Full suite and throttle probe
type: Verification
status: Closed
severity: -
module: "STOR"
---
### Full backend suite plus targeted probes run green on the working tree.
> [!check]  Detailed Verification
> - **Test Case:** One-off container (studyfuel-app:latest, DB studyfuel_pf3_work), php artisan test over the whole suite; scratch probes for throttle behaviour, NUL bytes and empty minutes (probe file removed afterwards).
> - **Result:** 982 passed (3723 assertions), 0 failed, 337 s. Throttle: the 31st PATCH in a minute returns 429.
> - **Conclusion:** Matches the claimed 982.
