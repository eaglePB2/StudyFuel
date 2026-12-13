---
issue_id: "SF-P6-PROF-003"
name: Password change assumes a token
type: Wishlist
status: Closed
severity: Low
module: "PROF"
---
### `currentAccessToken()->id` would crash for a cookie (non-token) session.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Defensive gap
> - **Observation:** backend/app/Http/Controllers/Profile/ProfileController.php:28 calls `$user->currentAccessToken()->id`. With a Sanctum stateful (cookie) request that is a TransientToken with no id, giving a 500 after the password was already changed. All current clients use bearer tokens, and the tests only use bearer.
> - **Root Cause:** No fallback when the current token is not a database token.
> - **Impact:** Low: unreachable today. The admin dashboard (AF) may use cookies later.
> - **Action Items:**
>   - [ ] `Backend`: Revoke only when the current token is a PersonalAccessToken (or use `?->id`), and add a test when a cookie client appears.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** c868187: ProfileController.php:29-33 revokes every personal token when the current token is not a PersonalAccessToken (cookie login) and keeps the current one for bearer logins; ProfileTest.php:100-109 covers it; docs/api/profile-v1.md:7 documents it. QA report: QA-SF-P1-SWEEP3-P01.
> - **Sign-off:** 
