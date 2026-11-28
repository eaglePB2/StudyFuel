---
issue_id: "SF-P2-AUTH-005"
name: Login returns 500 for array email
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### POST /login with email as an array (email[]=x) crashes in the rate limiter with a 500 instead of a 422.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Robustness: unvalidated input
> - **Observation:** AppServiceProvider.php:27 casts $r->input('email') to string before validation; PHP raises 'Array to string conversion', which Laravel turns into ErrorException (the throw was reproduced with an error handler in the app image; the HTTP request itself was not executed). LoginRequest would otherwise return 422 (rule string, LoginRequest.php:20).
> - **Root Cause:** The limiter closure runs before validation and does not guard the type.
> - **Impact:** Any client can trigger 500s and log noise; the contract says field validation is 422. No test covers a non-string email.
> - **Action Items:**
>   - [ ] `Backend`: Add an is_string() guard in the limiter key (fall back to IP only) and a feature test for email[] on login.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Email::normalise returns null for non-strings (backend/app/Support/Email.php:12); validators reject them with 422 and the limiter falls back to IP-only; covered by the dataset at backend/tests/Feature/Auth/LoginTest.php:85 and RegisterTest.php:121.
> - **Sign-off:** 
