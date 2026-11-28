---
issue_id: "SF-P2-AUTH-012"
name: Login, logout, session, deactivation
type: Verification
status: Closed
module: "AUTH"
---
### Login is uniform for bad email and bad password, deactivated accounts are blocked at login and on every authenticated route, and logout revokes only the current token.
> [!check]  Detailed Verification
> - **Test Case:** LoginTest.php:12-50, SessionTest.php:6-69; AuthController.php:31-52; EnsureAccountActive.php:14-21; EnsureEmailIsVerified.php:15-23; config/sanctum.php:53.
> - **Result:** Same 422 invalid_credentials for both failures; unverified student gets a token; 403 only after a correct password; an old token of a deactivated user gets 403; logout is 204 and other tokens stay valid; /me returns the User resource with E.164 phone or null; verified middleware returns JSON 403 email_unverified; /api/user is 404; sanctum.expiration = 43200.
> - **Conclusion:** Meets contract apart from the timing leak in SF-P2-AUTH-002.
