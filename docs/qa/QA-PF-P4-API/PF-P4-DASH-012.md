---
issue_id: "PF-P4-DASH-012"
name: Demo seeder
type: Verification
status: Closed
severity: -
module: "DASH"
---
### Refuses outside local/testing, idempotent, fixed seed, not in DatabaseSeeder, no payments or stock change, fictional data, no future orders.
> [!check]  Detailed Verification
> - **Test Case:** PartnerSalesDemoSeederTest (5 cases) and code read.
> - **Result:** All pass: 15 ratings, Payment count 0, stock unchanged, rerun gives identical counts and revenue, production env throws, DatabaseSeeder untouched; email is @studyfuel.test, comments prefixed 'Demo review:'; orders after now are skipped.
> - **Conclusion:** Verified.
