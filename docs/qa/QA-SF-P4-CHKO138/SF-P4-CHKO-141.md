---
issue_id: "SF-P4-CHKO-141"
name: "API doc mapping line is stale"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# docs/api/checkout-v1.md says the app maps amount_too_small to its own copy; it now uses the server's minimum_sen.

## Summary

### Description

docs/api/checkout-v1.md:102 reads 'The app maps payment_refunded and amount_too_small to its own copy (CheckoutMessages)'. For amount_too_small the app now shows the server's minimum_sen (checkout_messages.dart:27-30) and a Back to cart button. Line 94 does not mention that the app needs minimum_sen.

### Expected behavior

* The doc states how the app handles amount_too_small at order create, with minimum_sen.

### Actual behavior

* The doc describes a fixed copy; the app message now carries the amount.

### Potential Impact

* Next developer may hard-code a minimum or drop minimum_sen from the API.

### Suggested Action Items

- [ ] `Backend`: None
- [ ] `Frontend`: Edit docs/api/checkout-v1.md:94 and :102 (one sentence each).

### References

- Report items: [SF-P4-CHKO-141](SF-P4-CHKO-141.md)
- Found in: audit 2026-12-22 of the uncommitted amount_too_small change (branch claude/chko-138-payment-errors-ca2adb)
- Related: [SF-P4-CHKO-138](../QA-SF-P4-PAYFIX/SF-P4-CHKO-138.md)

## Detail

**Issue classification:** Documentation drift

**Root cause:** Doc not updated with the change.

**Evidence:**

- grep of docs/api/checkout-v1.md lines 94, 102.

**Not checked:** Other docs (design, FAQ) were not searched.

## History

- 2026-12-23: Resolved in QA-SF-P1-READMEDOCS (PASS, see docs/qa/QA-SF-P1-READMEDOCS/QA-SF-P1-READMEDOCS-P00-Report.md).
