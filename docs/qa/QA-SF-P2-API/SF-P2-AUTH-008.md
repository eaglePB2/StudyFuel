---
issue_id: "SF-P2-AUTH-008"
name: Test gaps around security rules
type: Wishlist
status: Closed
severity: Medium
module: "AUTH"
---
### The 79 tests do not cover throttle-key normalisation, enumeration oracles, timing, concurrent consume or non-string input.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage
> - **Observation:** Covered well: code hashing, expiry, 5-attempt burn, reissue replace, token revocation, deactivation, role, phone and password rules (tests/Feature/Auth/*). Missing: padded-email login throttle (LoginTest.php:55), multi-request reset enumeration (PasswordResetTest.php:88), array email on login, concurrent verify (lockForUpdate path, EmailCodes.php:50).
> - **Root Cause:** Tests assert the happy contract, not adversarial variants.
> - **Impact:** Bugs SF-P2-AUTH-001, 003 and 005 shipped with a green suite.
> - **Action Items:**
>   - [ ] `Backend`: Add the adversarial tests above when fixing 001-005.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Adversarial tests added: padded/array email throttle and login (LoginTest.php), enumeration-uniform reset and burned/expired as invalid_code (PasswordResetTest.php:88-126), register rollback on mail failure (RegisterTest.php:113). Suite is 92 tests. Concurrent consume remains untested.
> - **Sign-off:** 
