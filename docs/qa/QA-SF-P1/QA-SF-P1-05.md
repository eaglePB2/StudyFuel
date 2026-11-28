---
issue_id: "QA-SF-P1-05"
name: Seeder idempotent, three roles
type: Verification
status: Closed
module: "CORE"
---
### Seeder creates one verified user per role and can be re-run.
> [!check]  Detailed Verification
> - **Test Case:** Ran migrate:fresh --seed then db:seed on dev DB, User::count(); RoleTest.php:42-53.
> - **Result:** Count stays 3; emails/passwords match README table.
> - **Conclusion:** Meets requirement 4.
