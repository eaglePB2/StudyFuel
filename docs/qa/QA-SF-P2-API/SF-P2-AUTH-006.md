---
issue_id: "SF-P2-AUTH-006"
name: Reset and verify guess controls
type: Wishlist
status: Closed
severity: Medium
module: "AUTH"
---
### Wrong guesses are counted per user only, so any anonymous caller can burn a victim's reset code, and /email/verify has no throttle.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Abuse resistance
> - **Observation:** Anyone who knows a victim's email can request forgot then send 5 wrong codes to burn it (EmailCodes.php:55-66); the victim must request again. Throttles are per IP only (AppServiceProvider.php:29-30), so distributed IPs can keep the victim locked out. /email/verify (backend/routes/api.php:22) has no throttle beyond the 5-attempt burn.
> - **Root Cause:** Attempt limiting is keyed on the code row only; there is no per-email or per-user rate limit.
> - **Impact:** Targeted nuisance DoS of password reset; brute-force risk stays low (about 5 in 1,000,000 per code) but reissue is unbounded across IPs.
> - **Action Items:**
>   - [ ] `Backend`: Add a per-email limiter on reset and a per-user limiter on verify; document the trade-off in the contract.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Still open
> - **Resolution:** Not addressed (intentionally deferred); no per-email limiter on reset or per-user limiter on verify.
> - **Sign-off:** 

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 81c20dc. `backend/app/Services/EmailCodes.php:61-75` counts wrong guesses per code hash and client IP (5 each), so another IP cannot burn the owner's code and a new code resets; `backend/routes/api.php:40` throttles /email/verify at 10/min per user. Proof: `Auth/EmailVerificationTest.php`, `Auth/PasswordResetTest.php` other-IP and fresh-code cases. Hardening residual (proxy IP, IPv6, cache store, no global cap): QA-SF-P4-02.
> - **Sign-off:** 
