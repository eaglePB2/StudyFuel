---
issue_id: "SF-P2-AUTH-003"
name: Reset reveals account via too_many_attempts
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### After a forgot request, five wrong reset guesses return too_many_attempts only for real active accounts, so reset is an email-existence oracle.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Security: account enumeration
> - **Observation:** Unknown or deactivated email always yields invalid_code (backend/app/Http/Controllers/Auth/PasswordResetController.php:32-33), while an existing account that was sent a code moves to too_many_attempts on the 5th wrong guess (backend/app/Services/EmailCodes.php:55-56,66). Sequence: forgot(email) then reset x5 with wrong codes; the response code differs. Each step fits the 3/min and 5/min per-IP throttles. PasswordResetTest.php:88 only checks one wrong guess.
> - **Root Cause:** Per-user attempt state is observable through a response that has no analogue for unknown emails.
> - **Impact:** Violates 'no account enumeration' (docs/api/auth-v1.md:83) and also reveals deactivation status.
> - **Action Items:**
>   - [ ] `Backend`: Make unknown/deactivated emails behave the same (for example a decoy per-email attempt counter in cache returning too_many_attempts after 5 wrong tries for any email), or return only invalid_code on the guest reset route. Add a test comparing the request sequence for known vs unknown email.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Guest reset returns only invalid_code for unknown, deactivated, wrong, expired and burned (backend/app/Http/Controllers/Auth/PasswordResetController.php:36-56); contract updated at docs/api/auth-v1.md:89 and the error table at line 17 still lists the codes for /email/verify (line 74). Residual timing oracle is a separate item, SF-P2-AUTH-015.
> - **Sign-off:** 
