---
issue_id: "SF-P6-PROF-005"
name: PUT /me/password rules verified
type: Verification
status: Closed
module: "PROF"
---
### Password change checks the current password, revokes other tokens and keeps the current one.
> [!check]  Detailed Verification
> - **Test Case:** ProfileController.php:23-29, ChangePasswordRequest.php, ProfileTest.php: 204; hash updated; only the calling token remains and still works on /auth/me; wrong or missing current password gives a field 422 with the `errors.current_password` shape; new password same as current, short, no digit, unconfirmed or missing gives 422; 5/min throttle; works for unverified; 401 and 403.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
