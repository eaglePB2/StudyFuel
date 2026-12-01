---
issue_id: "SF-P4-CHKO-005"
name: Row locks held across PayPal HTTP calls
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### Capture holds the order and food row locks while it waits on PayPal (up to roughly 30 s with the 401 retry), and POST /orders keeps its transaction open during the gateway call.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Performance / concurrency
> - **Observation:** backend/app/Http/Controllers/Checkout/OrderController.php:85-120 locks the order and foods then calls the gateway (timeout 10 s, connect 5 s; token fetch and a 401 retry add more: PayPalGateway.php:95-105, 120-125). Other captures of the same foods, and the bulk cancel in POST /orders (line 40), wait on those locks; create also holds its transaction open during createOrder (line 57).
> - **Root Cause:** Contract-mandated single transaction.
> - **Impact:** A slow PayPal makes busy stalls queue behind each other. Acceptable at campus scale.
> - **Action Items:**
>   - [ ] `Backend`: Consider a lower capture timeout, or a lock_timeout so waiters fail fast with a retryable error instead of hanging.
>   - [ ] `Frontend`: None
