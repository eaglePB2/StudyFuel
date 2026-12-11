---
issue_id: "SF-P1-CORE-033"
name: Data is fictional, no committed secrets
type: Verification
status: Closed
module: "CORE"
---
### All accounts, stalls and names are invented, and no real credential is committed.
> [!check]  Detailed Verification
> - **Test Case:** Read of the seeder, drivers and spec.
> - **Result:** Every email ends @footage.example (asserted in `DemoFootageTest.php:86-92`); stalls are invented; no images. Admin password only from `config('studyfuel.admin_demo_password')` and the seeder throws without it (`DemoFootageSeeder.php:84-85`, test line 95). The shared password `demo-footage-pass` is a documented fictional constant for local demo accounts. Runner generates a random admin password per run.
> - **Conclusion:** Verified. Exposure in error output is SF-P1-CORE-026.
