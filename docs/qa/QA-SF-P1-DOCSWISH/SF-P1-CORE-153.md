---
issue_id: "SF-P1-CORE-153"
name: "checkout-v1 says only paypal works"
type: "Wishlist"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# docs/api/checkout-v1.md:122 still says any environment other than local or testing needs `PAYMENT_DRIVER=paypal`, but Stripe is also accepted and is now the documented provider.

## Summary

### Description

docs/api/checkout-v1.md:122 still says any environment other than local or testing needs `PAYMENT_DRIVER=paypal`, but Stripe is also accepted and is now the documented provider.

### Expected behavior

* The driver note lists every accepted driver: `stripe` and `paypal` outside local and testing, `fake` only in local and testing.

### Actual behavior

* The line (edited in this change, to add the `queue` remark) says only `paypal` is accepted outside local and testing; `backend/app/Providers/PaymentServiceProvider.php:27-29` also builds the Stripe gateway, and its error text says "use stripe or paypal".

### Suggested Action Items

- [ ] `Docs`: name `stripe` next to `paypal` in docs/api/checkout-v1.md:122.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Medium.

**Root cause:** Wording written before or without checking the neighbouring text.

**Evidence:**

- docs/api/checkout-v1.md:122 against PaymentServiceProvider.php:25-31 (match arms) and :40 (error message).

**Not checked:** None

## History

- 2026-12-23: Closed. checkout-v1.md now says stripe or paypal outside local/testing.

**Re-audit 2026-12-23 (e7ac658):** Closed, confirmed. docs/api/checkout-v1.md now names stripe and paypal outside local/testing (matches PaymentServiceProvider.php:27-29).
