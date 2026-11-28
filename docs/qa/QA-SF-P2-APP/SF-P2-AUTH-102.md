---
issue_id: "SF-P2-AUTH-102"
name: Deactivated 403 keeps session
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### An authenticated call returning 403 account_deactivated shows a banner but does not end the session, unlike startup.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Session handling
> - **Observation:** Contract: any authenticated call with an old token returns 403 account_deactivated. Only SessionNotifier.start treats it as session-ending; verify, resend and logout paths do not. A deactivated unverified student sees an error banner on the verify screen and stays signed in (Log out still works).
> - **Root Cause:** session_notifier.dart:122 (_endsSession used only in start); api_client.dart:84-92 (UnauthorizedInterceptor handles 401 only)
> - **Impact:** Deactivated user is left on a screen where nothing can succeed. Not a security issue, the server enforces it.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Treat 403 account_deactivated like 401 in UnauthorizedInterceptor (or in verifyEmail/resendCode): sign out and show the deactivated message on login.

> [!check] 2026-11-28 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Promoted to must-fix by the manager and fixed. UnauthorizedInterceptor now fires on endsSession(error) (401 or code account_deactivated) for requests that carried a bearer token (app/lib/core/api/api_client.dart:80-105); SessionNotifier.handleUnauthorized sets a one-shot sessionNoticeProvider for deactivation and clears token and session (app/lib/features/auth/session_notifier.dart:99-106, 124-137); LoginScreen shows it as a banner and clears it after the first frame (app/lib/features/auth/login_screen.dart:49-56). 403 email_unverified does not match and keeps the session; a tokenless login 403 sets no notice. No interceptor loop (the callback makes no requests). Tests: app/test/features/auth/auth_robustness_test.dart:241-315, 331+. Verified. Residual (Low, no action): an authenticated 403 arriving after sign-out could leave a notice that shows on the next login screen mount.
> - **Sign-off:** 
