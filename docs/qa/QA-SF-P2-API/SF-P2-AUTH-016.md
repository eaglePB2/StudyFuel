---
issue_id: "SF-P2-AUTH-016"
name: Transaction and defer behaviour
type: Verification
status: Closed
module: "AUTH"
---
### Nested transactions keep the attempt counter, register rolls back on mail failure, and deferred forgot work cannot fail the response.
> [!check]  Detailed Verification
> - **Test Case:** Code read of EmailCodes.php:44-69 and PasswordResetController.php:36-52 plus PasswordResetTest.php:110-126 and RegisterTest.php:113; full suite run.
> - **Result:** consume returns ?ApiError and never throws on a wrong code, so the outer reset transaction commits normally and the attempts update persists (nested DB::transaction is a savepoint, the failure branch commits it). A throw after a successful consume (password save) rolls back the code deletion, which is the desired behaviour. Register's mail failure rolls back the user. forgot's deferred closure runs after the response, so mail exceptions are reported and not returned.
> - **Conclusion:** The claim holds. 92 tests pass; Pint passes (62 files).
