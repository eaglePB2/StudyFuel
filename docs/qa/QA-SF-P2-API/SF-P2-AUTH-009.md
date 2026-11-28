---
issue_id: "SF-P2-AUTH-009"
name: Email code service rules
type: Verification
status: Closed
module: "AUTH"
---
### EmailCodes meets every contract rule: hashed, 15 min, 5 attempts burn, deleted on use, replaced on reissue, shared by verify and reset.
> [!check]  Detailed Verification
> - **Test Case:** EmailVerificationTest.php:18-131 and PasswordResetTest.php:63-129; code read of backend/app/Services/EmailCodes.php and migration 2026_11_28_110100.
> - **Result:** Bcrypt in code_hash; composite PK (user_id, purpose) with upsert replaces; expires_at = now + 15 min; attempts >= 5 burns even for the right code; row deleted on success; verify code cannot reset and vice versa; the wrong-attempt update commits because the failure is returned, not thrown, inside the transaction; lockForUpdate serialises concurrent attempts; random_int gives a zero-padded 6-digit code.
> - **Conclusion:** Meets contract (docs/api/auth-v1.md:36-40).
