---
issue_id: "QA-SF-P1-SWEEP3-P03"
name: Per-student order lock in place
type: Verification
status: Closed
module: "CHKO"
---
### POST /orders locks the student row inside the transaction before it cancels and inserts, so one student creates orders one at a time (SF-P4-CHKO-009, 25e633b).
> [!check]  Detailed Verification
> - **Test Case:** OrderController.php:44 `User::query()->whereKey($user->id)->lockForUpdate()->first()` sits inside DB::transaction (line 36), after the quote and before the `uncaptured()` pending update (45-47), which is unchanged: an order with a capture id is still never cancelled or expired. Under READ COMMITTED the second request waits on the lock, then its UPDATE sees the first request's committed pending order and cancels it, leaving one pending order. The quoter has no student-specific rule that could go stale before the lock (grep of CheckoutQuoter.php found no user lookup). CreateOrderTest.php:174-189 asserts the lock query runs at a deeper transaction level than the test's own. docs/api/checkout-v1.md:25 matches.
> - **Result:** Pest CreateOrderTest: pass. A real two-connection race was not run (needs two PHP processes); the guarantee rests on Postgres row-lock semantics.
> - **Conclusion:** Fixed. Two follow-ups are logged as a Wishlist (lock is held during the PayPal call; the test does not pin the lock's position). Callout added to SF-P4-CHKO-009.
