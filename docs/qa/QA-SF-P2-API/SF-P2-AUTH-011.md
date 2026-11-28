---
issue_id: "SF-P2-AUTH-011"
name: Register rules
type: Verification
status: Closed
module: "AUTH"
---
### Registration enforces exact domain match, Malaysian phone normalisation, the password rule and the name rule, and ignores any role.
> [!check]  Detailed Verification
> - **Test Case:** RegisterTest.php:11-105; RegisterRequest.php:12-45; AuthController.php:23-24.
> - **Result:** Domain compared with strict in_array on the text after the last @, lower-cased, against a lower-cased config list (lookalikes rejected; empty config rejects all); phone strips spaces/dashes, accepts 01x, 601x, +601x and stores +601 with 8-9 digits; password min 8 with letter, number and confirmation; name max 100; role set via forceFill(Role::Student) and not in #[Fillable] (User.php:17); email stored lowercase; unverified token returned and a hashed verify code emailed.
> - **Conclusion:** Meets contract (docs/api/auth-v1.md:44-54).
