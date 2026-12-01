---
issue_id: "SF-P4-CHKO-008"
name: README lacks Checkout API section
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### backend/README.md has no Checkout section, no PAYMENT_DRIVER / PAYPAL_* notes, and still says no route needs verified.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation accuracy
> - **Observation:** backend/README.md:77 ends with 'No route needs `verified` yet; ordering (P4) will.' while backend/routes/api.php:42 now puts verified on the checkout routes. The new env keys (backend/.env.example:64-68), the dev fake-paypal page and the 502/throttle behaviour are not described.
> - **Root Cause:** README not revisited for P4.
> - **Impact:** Developers do not learn how to switch to the sandbox (PAYMENT_DRIVER=paypal, restart app queue).
> - **Action Items:**
>   - [ ] `Backend`: Add a Checkout API section and fix README.md:77.
>   - [ ] `Frontend`: None
