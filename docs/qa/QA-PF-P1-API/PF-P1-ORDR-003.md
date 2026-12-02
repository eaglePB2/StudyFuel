---
issue_id: "PF-P1-ORDR-003"
name: Access rules
type: Verification
status: Closed
module: "ORDR"
---
### Only active, verified merchants with a shop pass; everyone else is rejected as the spec says.
> [!check]  Detailed Verification
> - **Test Case:** AccessTest.php: no token 401; student and admin 403 forbidden; merchant without shop 403 forbidden; unverified 403 email_unverified; deactivated 403 account_deactivated; each over all four endpoints.
> - **Result:** backend/routes/api.php:59-65 chains auth:sanctum, active, verified, merchant; EnsureMerchant.php:16 checks role and shop. All pass.
> - **Conclusion:** Matches the Access section.
