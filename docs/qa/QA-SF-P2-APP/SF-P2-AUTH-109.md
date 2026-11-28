---
issue_id: "SF-P2-AUTH-109"
name: No enumeration on forgot password
type: Verification
status: Closed
module: "AUTH"
---
### Forgot password gives the same outcome whether or not the account exists.
> [!check]  Detailed Verification
> - **Test Case:** Read ForgotPasswordScreen._submit: only throttle and no-connection errors surface; every other outcome continues to the reset screen with a neutral notice.
> - **Result:** forgot_password_screen.dart:62-72 treats 422 and other errors as success; the reset notice is identical for existing and unknown accounts. Tests cover this.
> - **Conclusion:** Contract satisfied.
