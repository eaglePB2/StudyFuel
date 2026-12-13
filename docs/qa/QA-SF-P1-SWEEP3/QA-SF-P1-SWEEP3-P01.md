---
issue_id: "QA-SF-P1-SWEEP3-P01"
name: Cookie-login password change fixed
type: Verification
status: Closed
module: "PROF"
---
### A password change from a cookie (session) login answers 204 and revokes every personal token (SF-P6-PROF-003, c868187).
> [!check]  Detailed Verification
> - **Test Case:** ProfileController.php:29-33 reads `currentAccessToken()` once and adds `whereKeyNot($current->id)` only `when($current instanceof PersonalAccessToken)`; a TransientToken (cookie login) has no row, so every personal token is deleted. New test ProfileTest.php:100-109 uses `actingAs($user, 'web')`, one extra token, and checks 204, 0 tokens left and the new password hashes. The bearer path is unchanged (existing test keeps the current device signed in, ProfileTest.php:90-98).
> - **Result:** Pest ProfileTest: pass (part of 89 passed, 421 assertions across ControlCharactersTest, RegisterTest, ProfileTest, CreateOrderTest).
> - **Conclusion:** Fixed. Semantics judged reasonable: a cookie session has no token of its own to keep, and a password change should sign out every mobile token (the safe direction). Documented at docs/api/profile-v1.md:7. Callout added to SF-P6-PROF-003.
