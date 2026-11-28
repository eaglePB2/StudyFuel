---
issue_id: "SF-P2-AUTH-010"
name: Endpoints, status codes, error bodies, throttles
type: Verification
status: Closed
module: "AUTH"
---
### Every endpoint returns the contracted status and body shape, error codes are correct and throttles are configured as specified.
> [!check]  Detailed Verification
> - **Test Case:** routes/api.php:12-25, ApiError.php:21-29, bootstrap/app.php:26-34, AppServiceProvider.php:25-30 against the contract tables; SessionTest.php:24, LoginTest.php:55, EmailVerificationTest.php:113, PasswordResetTest.php:54,144.
> - **Result:** 201/200/204/202 as specified; 401 unauthenticated for missing, bogus and expired tokens; 403 account_deactivated and email_unverified; 422 code bodies have no errors key; 429 has code throttled plus retry_after; throttles login 5/min email+IP, resend 1/min user, forgot 3/min IP, reset 5/min IP; a stale bearer does not block register/login (no guest middleware); authenticated routes sit behind auth:sanctum + active.
> - **Conclusion:** Meets contract, except the throttle-key defect in SF-P2-AUTH-001.
