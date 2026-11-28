---
issue_id: "SF-P2-AUTH-013"
name: Password reset behaviour
type: Verification
status: Closed
module: "AUTH"
---
### Reset changes the password, revokes all tokens, verifies the email, and treats unknown, deactivated and wrong-code cases alike on a single request.
> [!check]  Detailed Verification
> - **Test Case:** PasswordResetTest.php:30-144; PasswordResetController.php:30-45.
> - **Result:** Forgot returns 202 for known, unknown and deactivated and mails only active accounts; reset returns 204, deletes every token (tokens()->delete()), sets email_verified_at when null, deletes the code, and enforces the password rule before touching the code; unknown or deactivated email gives invalid_code.
> - **Conclusion:** Meets contract on single-request behaviour; multi-request oracle in SF-P2-AUTH-003, timing in SF-P2-AUTH-004.
