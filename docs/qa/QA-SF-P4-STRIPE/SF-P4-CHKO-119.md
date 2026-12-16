---
issue_id: "SF-P4-CHKO-119"
name: RM 2.00 Stripe minimum not pre-checked
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### An order under RM 2.00 reaches Stripe, is refused, and the student gets a generic 502.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness / edge case
> - **Observation:** docs/payments/stripe.md states Stripe's MYR minimum is RM 2.00 and that a cheaper order answers 502 payment_gateway_error. CheckoutQuoter has no minimum-total rule and StripeGateway.php:36 does not map the Stripe error to anything the app can explain. The RM 2.00 figure is from the builder's doc and was not verified against Stripe here (guess).
> - **Root Cause:** No driver-specific minimum in the quote.
> - **Impact:** A cheap single item cannot be bought with Stripe and the app shows 'Stripe not responding' style text.
> - **Action Items:**
>   - [ ] `Backend`: Add a minimum-total reason to the quote when the driver is stripe, or a clear error code.
>   - [ ] `Frontend`: None
