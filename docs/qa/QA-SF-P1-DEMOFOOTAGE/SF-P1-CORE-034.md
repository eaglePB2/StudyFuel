---
issue_id: "SF-P1-CORE-034"
name: Seeded counts meet the brief
type: Verification
status: Closed
module: "CORE"
---
### Seeded data meets the brief counts.
> [!check]  Detailed Verification
> - **Test Case:** Counted from `DemoFootageSeeder.php:55-99` and the seeder test.
> - **Result:** 5 active stalls open 00:00-23:59:59 on all 7 weekdays; foods per stall 8, 7, 7, 8, 8 (all >= 6); history of 28 days (Banyan) and 21 days (others), roughly 700 orders (test asserts >= 300 and >= 14 distinct days); refunded orders present (every 37th); about 40 ratings (test >= 30); fixed order SF-LUNCH2 collected at Banyan; no order in the future.
> - **Conclusion:** Verified.
