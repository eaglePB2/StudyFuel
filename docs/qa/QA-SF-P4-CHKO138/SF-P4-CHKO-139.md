---
issue_id: "SF-P4-CHKO-139"
name: "Stale minimum notice disables Pay"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# A stored minimum notice keeps Pay disabled if the server minimum later drops.

## Summary

### Description

The amount_too_small notice stays in paymentProvider (not auto-dispose) until a payment succeeds or reset() is called. checkout_pay_bar.dart:42-43 disables Pay from that stored minimumSen, not from a fresh server value.

### Expected behavior

* Pay re-enables when the server no longer enforces the old minimum (config change, other gateway).

### Actual behavior

* Pay stays disabled while quote total is below the stored minimumSen, until app restart or a successful payment.

### Potential Impact

* Rare: only after an operator lowers STRIPE_MIN_AMOUNT_SEN or switches gateway while the app is open; the student cannot retry.

### Suggested Action Items

- [ ] `Backend`: None
- [ ] `Frontend`: Clear the notice (reset()) when the checkout screen opens or when the cart/quote changes, or let Pay stay enabled and rely on the server answer.

### References

- Report items: [SF-P4-CHKO-139](SF-P4-CHKO-139.md)
- Found in: audit 2026-12-22 of the uncommitted amount_too_small change (branch claude/chko-138-payment-errors-ca2adb)
- Related: [SF-P4-CHKO-138](../QA-SF-P4-PAYFIX/SF-P4-CHKO-138.md)

## Detail

**Issue classification:** Edge case, state lifetime

**Root cause:** payment_notifier.dart:19 NotifierProvider with no autoDispose; reset() is called only from payment_success_view.dart:22,30. checkout_pay_bar.dart:42-43, checkout_body.dart:38-44 read the stored minimum.

**Evidence:**

- Static read of the code; no test reproduces it.

**Not checked:** Not run on a device.

## History
