---
issue_id: "AF-P1-CORE-101"
name: Panel access and policies
type: Verification
status: Closed
module: "CORE"
---
### Only verified, active admins enter the panel; Admins screens are super-admin only, including direct Livewire.
> [!check]  Detailed Verification
> - **Test Case:** PanelAccessTest, AdminPolicyTest: 6 role/state cases over HTTP, direct Livewire mount of List/Create/Edit by a non-super admin, guest redirect, student/partner login refused, 6th login attempt refused, deactivated admin session gets 403.
> - **Result:** All pass. No delete ability exists for any account or audit row.
> - **Conclusion:** Access spec section met.
