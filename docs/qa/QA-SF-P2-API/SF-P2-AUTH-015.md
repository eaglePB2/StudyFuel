---
issue_id: "SF-P2-AUTH-015"
name: Reset timing leaks account existence
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### POST /password/reset skips the hash check for known accounts with no live code, so response time still reveals whether an email has an account.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security: account enumeration (timing)
> - **Observation:** Unknown accounts always pay a hash via DummyHash::check (backend/app/Http/Controllers/Auth/PasswordResetController.php:54-59). Known accounts go through EmailCodes::consume, which returns before any Hash::check when there is no code row (backend/app/Services/EmailCodes.php:49-51), when attempts >= 5 (lines 52-54), and when the code is expired (lines 55-57). The most common case, a real account that never requested a reset, therefore takes about one bcrypt cheaper than an unknown email.
> - **Root Cause:** DummyHash equalises only the unknown-account branch; consume has three early returns that skip hashing.
> - **Impact:** The response bodies were made uniform (SF-P2-AUTH-003) but a timer separates the cases, so the contract line "never reveals that the account exists" (docs/api/auth-v1.md:89) is not met. Bounded by 5/min per IP, so Medium.
> - **Action Items:**
>   - [ ] `Backend`: In EmailCodes::consume (or the reset controller) run DummyHash::check on the no-row, burned and expired branches, so every failure path does exactly one hash check; add a test that Hash::check is called once for each failure kind (pattern at LoginTest.php:103).
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** EmailCodes::consume now calls DummyHash::check on the no-row, burned and expired branches (backend/app/Services/EmailCodes.php:54-66); the wrong-code branch does its one real Hash::check (line 69), and success does that same one. PasswordResetController keeps DummyHash only for unknown/deactivated accounts (backend/app/Http/Controllers/Auth/PasswordResetController.php:63-68), where consume is never called, so each path has exactly one check. Verify path uses consume only, so it is also one. Test backend/tests/Feature/Auth/PasswordResetTest.php:182 swaps a counting HashManager (backend/tests/Pest.php:52-72) and asserts exactly 1 check for unknown, no-row, burned, expired and wrong; the counter would catch 0 or 2.
> - **Sign-off:** 
