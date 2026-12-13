---
issue_id: "SF-P4-CHKO-002"
name: Paid at PayPal but commit fails
type: Wishlist
status: Closed
severity: Medium
module: "CHKO"
---
### If PayPal captures but the local commit fails, the retry re-checks stock first and can mark an already-paid order failed.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data consistency / money (author note 2)
> - **Observation:** backend/app/Http/Controllers/Checkout/OrderController.php:96-101 runs the stock re-check before the gateway call (line 104), all inside one transaction (line 85). If the capture succeeds and the later writes (lines 113-117) or the commit fail (DB drop, lock timeout, process kill, request timeout), the rollback leaves the order pending_payment with PayPal already charged. A retry hits the stock check first; if another student bought the last unit meanwhile the order becomes failed and out_of_stock tells the student they were not charged, which is false.
> - **Root Cause:** The contract orders the steps this way and puts the gateway call inside the transaction; nothing records outside it that a capture was attempted or succeeded.
> - **Impact:** Rare (needs a failure in a window of milliseconds, or a crash) but the result is a charged student with a failed order and a wrong message. Medium because probability is low and impact is money. Contract-compliant, so not a Bug.
> - **Action Items:**
>   - [ ] `Backend`: Cheap mitigations: (a) before failing on out_of_stock, look the order up at the gateway (GET order) and if it is already COMPLETED finish it as paid; or (b) persist payment.status captured in its own short transaction right after gateway success, and treat an already captured payment as paid on retry before the stock check. Needs a one-line contract note either way.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by d726e9d. `backend/app/Http/Controllers/Checkout/OrderController.php:99-168`: the gateway call is outside the transaction, capture_id and Captured commit alone (:149), a retry skips expiry, stock and visibility checks (:105-119) and only finishes paid (:152-166), stock clamped at 0. Proof: `Checkout/CaptureOrderTest.php` retry cases (stock gone and hidden, after expiry, one capture call). Residual resolved: a charged unfinished order is no longer expired or cancelled by GET/cancel/new order (QA-SF-P4-01, fixed by 6ca056d, docs/qa/QA-SF-P4-SWEEP2/). Still open: a crash before capture_id (QA-SF-P4-03).
> - **Sign-off:** 
