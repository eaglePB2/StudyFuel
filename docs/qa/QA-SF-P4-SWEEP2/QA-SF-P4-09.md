---
issue_id: "QA-SF-P4-09"
name: Verify/reset attempts per IP
type: Verification
status: Closed
module: "AUTH"
---
### An attacker IP cannot exhaust the owner's attempts; a new code resets; /email/verify is throttled.
> [!check]  Detailed Verification
> - **Test Case:** Read EmailCodes.php:27-82 and both callers; ran EmailVerificationTest and PasswordResetTest (other-IP owner succeeds, fresh code gives fresh budget, verify 11th request is 429).
> - **Result:** Pass. Key includes the code hash, so a re-sent code has a fresh budget; owner on another IP is untouched; the 5th wrong guess still answers too_many_attempts; callers return (not throw) so the cache hit survives consume's transaction; verify has throttle:auth-verify 10/min per user (routes/api.php:40). Hardening gaps (proxy, IPv6, cache store, no global cap) logged as QA-SF-P4-02.
> - **Conclusion:** Fixed for the stated rule.
