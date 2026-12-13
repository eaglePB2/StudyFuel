---
issue_id: "QA-SF-P1-SWEEP3-P02"
name: Concurrent duplicate register is 422
type: Verification
status: Closed
module: "AUTH"
---
### A register that loses the race between the `unique` rule and the insert answers the same 422 on `email`, not 500 (SF-P2-AUTH-007, 704340f).
> [!check]  Detailed Verification
> - **Test Case:** AuthController.php:28-41 wraps the transaction and catches UniqueConstraintViolationException; it rethrows unless the message contains `users_email_unique` (the index name from 0001_01_01_000000_create_users_table.php:17), otherwise throws ValidationException with `validation.unique` text. Other unique violations still surface as 500, so nothing is masked. The transaction rolled back before the catch, so no half-created user or code row. RegisterTest.php:80-93 injects the race through a `User::creating` hook and asserts the exact 422 body. The two other points of the finding are already fixed: DB transactions (AuthController, PasswordResetController, earlier re-audit) and queued mail (EmailCodeNotification implements ShouldQueue with afterCommit, EmailCodeNotification.php:12,21). docs/api/auth-v1.md:52-53 matches.
> - **Result:** Pest RegisterTest: pass.
> - **Conclusion:** Fixed, all three points of the finding are now done, no leftover. Callout added to SF-P2-AUTH-007.
