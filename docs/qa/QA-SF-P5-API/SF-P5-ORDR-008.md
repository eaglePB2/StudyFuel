---
issue_id: "SF-P5-ORDR-008"
name: Dev command forward only and gated
type: Verification
status: Closed
module: "ORDR"
---
### orders:dev-advance moves forward only, stamps skipped steps, refuses unpaid orders and is env-gated.
> [!check]  Detailed Verification
> - **Test Case:** backend/tests/Feature/Orders/DevAdvanceTest.php: one step, multi-step jump stamps every skipped step, same/backwards/out-of-chain/bogus refused, pending/expired/cancelled/failed refused, unknown code refused; row locked in a transaction (backend/app/Console/Dev/OrdersDevAdvance.php:21-22); registered only for local/testing (AppServiceProvider.php:38; test gap in SF-P5-ORDR-003).
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
