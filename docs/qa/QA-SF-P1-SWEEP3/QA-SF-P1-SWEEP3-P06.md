---
issue_id: "QA-SF-P1-SWEEP3-P06"
name: Invalid UTF-8 and NUL still 500
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### Other free-text and credential fields still answer 500 for invalid UTF-8 (and a NUL in the login password), because the new rule checks control characters only.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Validation gap, same class as the NUL fixes
> - **Observation:** Probe in the s3b container (scratch Pest file, removed after): form-encoded `name` with byte 0xFF gives 500 on PATCH /me, PATCH /partner/store and POST /auth/register; login with an email holding 0xFF gives 500; login with a password containing a NUL gives 500. A JSON body with invalid UTF-8 is already 422 (decoded by Laravel). NoControlCharacters.php:16-22 has no `mb_check_encoding`; only browse q and partner q carry a UTF-8 closure (FoodIndexRequest.php:13-18 in both). Login/password-reset email and password fields are not covered by the rule. The 500s are on unauthenticated routes, but need a crafted request.
> - **Root Cause:** PostgreSQL rejects invalid UTF-8 and NUL; nothing converts that to 422 before the query.
> - **Impact:** A crafted client gets a 500 and an error log line; no data is written or leaked. No effect on the app, which only sends valid text.
> - **Action Items:**
>   - [ ] `Backend`: Add a UTF-8 check inside NoControlCharacters (one place), apply it to login `email`/`password`, forgot/reset email, and the other free-text fields; or map the Postgres 'invalid byte sequence' exception to 422 once, centrally. Add tests for form-encoded 0xFF and a NUL password.
>   - [ ] `Frontend`: None
