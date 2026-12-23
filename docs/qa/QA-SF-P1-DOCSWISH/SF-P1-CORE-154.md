---
issue_id: "SF-P1-CORE-154"
name: "CLAUDE.md says Stripe only"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# CLAUDE.md:20 now says "Stripe (test mode) only", but the code keeps a selectable PayPal driver (`PAYMENT_DRIVER=paypal`) next to Stripe and fake.

## Summary

### Description

CLAUDE.md:20 now says "Stripe (test mode) only", but the code keeps a selectable PayPal driver (`PAYMENT_DRIVER=paypal`) next to Stripe and fake.

### Expected behavior

* CLAUDE.md and the architecture README agree on which providers exist, or say PayPal is kept but unused.

### Actual behavior

* CLAUDE.md says only Stripe; docs/architecture/README.md ("Facts that differ from older prose") says three drivers exist and the diagrams show all three.

### Suggested Action Items

- [ ] `Decision`: PO to choose "Stripe (test mode); PayPal driver kept but not the documented path" or to remove the driver.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Wording written before or without checking the neighbouring text.

**Evidence:**

- CLAUDE.md:20; backend/app/Providers/PaymentServiceProvider.php:27-29; docs/architecture/README.md, "Facts that differ" bullet.

**Not checked:** None

## History

- 2026-12-23: Closed by PO decision (changed): the PayPal driver stays in the code, so CLAUDE.md and PRODUCT.md now name Stripe (in use) and PayPal sandbox plus the fake driver. The other PayPal docs stay as they are.
