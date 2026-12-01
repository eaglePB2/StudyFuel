---
issue_id: "SF-P5-ORDR-014"
name: Shared advance logic and command behaviour
type: Verification
status: Closed
module: "ORDR"
---
### The command and the HTTP hook share Order::advanceByCode, with forward-only and unpaid refusals unchanged.
> [!check]  Detailed Verification
> - **Test Case:** backend/app/Models/Order.php:55-66 locks the row in a transaction, refuses a missing or non-chain status, then advanceTo() throws on same, backwards or unpaid; OrdersDevAdvance.php:20-27 and DevAdvanceController.php:17-28 only map exceptions to a console message / 404 / 422 invalid_transition, with no duplicated rules. An array status is handled (is_string check, test with [['ready']]). Existing DevAdvanceTest.php still passes untouched; DevAdvanceHttpTest.php covers single step, chain, skipped-step stamps, same/backwards, four unpaid statuses, missing/invalid status, unknown code. Command success line is now `CODE: newstatus` instead of `CODE: old -> new`: judged acceptable (dev output, no test or doc relies on it). Doc section matches behaviour (200 body, 404, 422 cases, CSRF-exempt) except the HTML 404 for a malformed code (SF-P5-ORDR-011). Full suite 513 passed.
> - **Result:** Pass.
> - **Conclusion:** No duplication; behaviour unchanged.
