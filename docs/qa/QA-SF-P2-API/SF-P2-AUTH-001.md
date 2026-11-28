---
issue_id: "SF-P2-AUTH-001"
name: Login throttle bypass via whitespace
type: Bug
status: Closed
severity: High
module: "AUTH"
---
### The login rate limiter can be bypassed by padding the email with whitespace, allowing unlimited password guesses.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security: brute force
> - **Observation:** The limiter key is built from the raw request input (backend/app/Providers/AppServiceProvider.php:26-27: strtolower((string) $r->input('email')).'|'.$r->ip()). Trimming happens later in LoginRequest::prepareForValidation (backend/app/Http/Requests/Auth/LoginRequest.php:9-14), after the throttle middleware has run. 'a@x.edu', ' a@x.edu' and 'a@x.edu ' are different buckets but resolve to the same account.
> - **Root Cause:** Throttle key is not normalised like the lookup key; the route throttle (backend/routes/api.php:15) runs before the FormRequest.
> - **Impact:** Contract promises 5/min per email+IP (docs/api/auth-v1.md:56); one IP gets effectively unlimited guesses per account by varying padding. LoginTest.php:55 only tests the identical-string case.
> - **Action Items:**
>   - [ ] `Backend`: Normalise (trim + lowercase, non-string falls back to IP only) inside the limiter closure exactly as LoginRequest does; add a test that ' A@x.edu ' and 'a@x.edu' share one bucket.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Limiter key now uses App\Support\Email::normalise (trim+lowercase, non-string gives IP-only) at backend/app/Providers/AppServiceProvider.php:26-27, the same helper the requests use via backend/app/Http/Requests/Auth/NormalisesEmail.php:9-14; padded and array cases tested in backend/tests/Feature/Auth/LoginTest.php.
> - **Sign-off:** 
