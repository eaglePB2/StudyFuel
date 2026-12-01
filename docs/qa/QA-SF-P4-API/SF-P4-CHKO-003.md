---
issue_id: "SF-P4-CHKO-003"
name: Request-Id reused for create and capture
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### The same PayPal-Request-Id (the order code) is sent for create, capture and the order lookup, which may make PayPal replay the first response.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness / unverified external contract
> - **Observation:** backend/app/Payments/PayPalGateway.php:43, :57-60 and :71 pass the order code as PayPal-Request-Id for POST /v2/checkout/orders, for POST .../capture and for the lookup. The contract mandates the code as the id, so this follows the spec. PayPal documents the id as an idempotency key kept for a period (at least 6 hours); I am not certain whether keys are scoped per endpoint. A replay of the create response on capture would never read as COMPLETED.
> - **Root Cause:** One key used for different operations on the same order.
> - **Impact:** If PayPal scopes keys globally, every real capture would return the stored create response (PAYER_ACTION_REQUIRED) and be read as declined. Unconfirmed; the sandbox run will show it.
> - **Action Items:**
>   - [ ] `Backend`: Confirm in the sandbox. If it misbehaves, use the code for create and code plus a suffix such as -capture for capture (still stable per order, so retries stay safe) and update the contract line.
>   - [ ] `Frontend`: None
