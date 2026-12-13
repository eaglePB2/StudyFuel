---
issue_id: "SF-P4-CHKO-001"
name: PayPal capture result shape unverified
type: Wishlist
status: Open
severity: Medium
module: "CHKO"
---
### A real PayPal capture whose response lacks purchase_units.0.payments.captures.0 would be read as declined although the money moved.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness / unverified external contract (author note 1)
> - **Observation:** backend/app/Payments/PayPalGateway.php:80-85 requires order status COMPLETED and purchase_units.0.payments.captures.0.status COMPLETED. No Prefer header is sent (PayPalGateway.php:116), and PayPal documents return=minimal as the default for capture (id, status, links), so the nested capture block is not guaranteed by the docs alone. A capture with status PENDING (risk review) is also mapped to declined (tests/Unit/PayPalGatewayTest.php:307) although PayPal may complete it later. Payload and error names (payer-action link, ORDER_NOT_APPROVED, INSTRUMENT_DECLINED, ORDER_ALREADY_CAPTURED, 422) match my knowledge of Orders v2; Context7 was unavailable so none of it was checked against live docs or the sandbox.
> - **Root Cause:** The success test is stricter than needed and depends on an optional part of the response; the unit tests fake exactly the shape the code expects, so they cannot catch a mismatch.
> - **Impact:** If the shape differs: the student is charged, the API answers 422 payment_declined, the order stays pending_payment and expires; there is no refund flow in P4. Cannot be confirmed offline, hence Wishlist, but the failure is silent and costs money.
> - **Action Items:**
>   - [ ] `Backend`: Send Prefer: return=representation on the capture call; treat top-level status COMPLETED as captured (capture status only as a secondary check; treat PENDING as retryable, not declined). Run the planned real sandbox capture and keep one recorded response as a test fixture.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Partly fixed
> - **Resolution:** Missing-captures half fixed in 5b73aa8: `PayPalGateway.php:60-62` sends Prefer: return=representation, `:108-117` looks the order up when COMPLETED has no capture block and throws (502) rather than declining. PENDING half left open and deferred by decision (PayPal sandbox is down): needs option (a), PaymentStatus::Pending plus reconcile; blocked on a working PayPal sandbox. Today a PENDING capture answers 422 payment_declined, never marks the order failed, stays pending_payment and can be retried, but the order may expire while the money settles. Finding stays Open.
> - **Sign-off:** 
