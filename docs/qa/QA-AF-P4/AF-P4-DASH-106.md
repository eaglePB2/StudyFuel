---
issue_id: "AF-P4-DASH-106"
name: Demo seeder is local/testing only, idempotent, fictional
type: Verification
status: Closed
module: "DASH"
---
### Seeder guard, idempotency and content.
> [!check]  Detailed Verification
> - **Test Case:** DashboardDemoSeederTest (production throws, DatabaseSeeder does not call it, second run leaves identical shops, foods, users and orders); read of the seeder.
> - **Result:** Five shops all named '(demo)', owners and students on @studyfuel.test with random passwords; a listed shop with no sales, a hidden shop with sales 55 to 99 days ago, and about 1 in 40 refunded orders. Command documented in docs/admin/af-p4-notes.md.
> - **Conclusion:** Meets the Demo data section.
