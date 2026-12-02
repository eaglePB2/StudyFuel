---
issue_id: "SF-P6-PROF-003"
name: Password change assumes a token
type: Wishlist
status: Open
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
