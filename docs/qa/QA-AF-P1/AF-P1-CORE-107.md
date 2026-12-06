---
issue_id: "AF-P1-CORE-107"
name: Mobile API regression and seeder
type: Verification
status: Closed
module: "CORE"
---
### The guest-redirect change in bootstrap/app.php keeps JSON 401 for /api and Accept: json; demo super admin is seeded only with ADMIN_DEMO_PASSWORD in local/testing.
> [!check]  Detailed Verification
> - **Test Case:** RoleTest seeder test, MakeAdminTest seeder cases (set, unset with warning, production), full suite run (see report).
> - **Result:** Pass.
> - **Conclusion:** No regression seen.
