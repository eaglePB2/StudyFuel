---
issue_id: "QA-SF-P1-04"
name: Role enum, default, mass-assignment
type: Verification
status: Closed
module: "CORE"
---
### Role cast, default and escalation protection hold.
> [!check]  Detailed Verification
> - **Test Case:** RoleTest.php:5-40; User.php:18 Fillable excludes role; migration enum CHECK.
> - **Result:** Cast works, default student, mass-assigned admin ignored, 'superuser' rejected by DB.
> - **Conclusion:** Meets requirement 4; no role escalation via mass assignment.
