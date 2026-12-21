Title: [SF-P4-CHKO-139..141] Checkout minimum-amount follow-ups

Low · CHKO

### Description

Three small follow-ups after the amount_too_small change.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-139](SF-P4-CHKO-139.md) | Stored minimum notice keeps Pay disabled until restart or a payment | Low |
| [SF-P4-CHKO-140](SF-P4-CHKO-140.md) | amount_too_small without minimum_sen still offers Try again | Low |
| [SF-P4-CHKO-141](SF-P4-CHKO-141.md) | docs/api/checkout-v1.md:94,102 out of date | Low |

### Expected behavior

* Pay is never locked by an old notice.
* No retry for amount_too_small in any form.
* The API doc matches the app.

### Actual behavior

* paymentProvider keeps the notice (payment_notifier.dart:19).
* Fallback goes to PaymentFailed with retry newOrder (payment_notifier.dart:131-135).
* Line 102 still says the app uses its own copy.

### Potential Impact

* Rare, Low: operator changes the minimum while the app is open, or the API omits minimum_sen.

### Suggested Action Items

- [ ] `Frontend`: SF-P4-CHKO-139, reset the notice when checkout opens or the quote changes
- [ ] `Frontend`: SF-P4-CHKO-140, retry none for amount_too_small without a minimum, plus a notifier test
- [ ] `Backend`: None
- [ ] `Frontend`: SF-P4-CHKO-141, edit docs/api/checkout-v1.md:94 and :102

### Screenshots

None, no visual defect shown.

### References

- Report items: [SF-P4-CHKO-139](SF-P4-CHKO-139.md), [140](SF-P4-CHKO-140.md), [141](SF-P4-CHKO-141.md)
- Found in: audit 2026-12-22, static read plus flutter test
- Related: [SF-P4-CHKO-138](../QA-SF-P4-PAYFIX/SF-P4-CHKO-138.md)
