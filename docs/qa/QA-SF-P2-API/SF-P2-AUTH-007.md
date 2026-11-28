---
issue_id: "SF-P2-AUTH-007"
name: Non-atomic register and reset
type: Wishlist
status: Open
severity: Low
module: "AUTH"
---
### Registration races and reset step ordering can leave inconsistent state or return 500.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Reliability
> - **Observation:** Register relies on the unique:users,email rule (RegisterRequest.php:25) then inserts (AuthController.php:23-24), so a concurrent duplicate hits the DB unique index (500). Reset consumes the code in its own transaction (PasswordResetController.php:35) and only then saves the password and deletes tokens (lines 37-42); a failure between them burns the code with the password unchanged. Register also saves the user before the code mail is sent, so a mail failure returns 500 after the account exists.
> - **Root Cause:** No wrapping transaction or unique-violation handling.
> - **Impact:** Rare; the user can retry.
> - **Action Items:**
>   - [ ] `Backend`: Wrap reset steps (consume, password, tokens) in one DB transaction; map UniqueConstraintViolationException on register to the 422 email error; queue the mail.
>   - [ ] `Frontend`: None

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Still open
> - **Resolution:** Register and reset now run in DB transactions (AuthController.php:22-30, PasswordResetController.php:36-52), fixing two of three points. Still open: a concurrent duplicate register hits the unique index as a 500 (no UniqueConstraintViolationException mapping), and mail is not queued. Low severity, wishlist only.
> - **Sign-off:** 
