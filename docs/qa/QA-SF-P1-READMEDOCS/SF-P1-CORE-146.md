---
issue_id: "SF-P1-CORE-146"
name: "Payment driver restart advice differs"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# docs/api/checkout-v1.md:122 says the PayPal sandbox check "restarts `app`", while docs/payments/stripe.md:13 says `--force-recreate app queue`.

## Summary

### Description

The changed sentence drops `queue` from the restart. The two documents now disagree about which services read `PAYMENT_DRIVER`. I did not find code in the queue that calls the gateway, so `app` may be enough, but the documents should say the same thing.

### Expected behavior

* One instruction in both documents, with the reason.

### Actual behavior

* Two different instructions for the same step.

### Suggested Action Items

- [ ] `Docs`: align checkout-v1.md:122 with stripe.md:13, or state why `queue` is not needed.

### Screenshots

None (text only).

### References

- Report items: [SF-P1-CORE-146](SF-P1-CORE-146.md)
- Found in: audit 2026-12-23, by reading the changed docs against the repo.
- Related: None

## Detail

**Issue classification:** Wishlist, Low. Inconsistent docs.

**Root cause:** Edit changed one document only.

**Evidence:**

- `git diff docs/api/checkout-v1.md` line "restarts `app queue`" to "restarts `app`".
- docs/payments/stripe.md:13.
- Not confirmed: whether a queued job ever resolves the gateway (grep of `app/Jobs` was not done beyond `PaymentServiceProvider`).

**Not checked:** None

## History

- 2026-12-23: Closed. checkout-v1.md and stripe.md both say restart `app` only; the queue worker never resolves the gateway (evidence in the DOCSWISH report).
