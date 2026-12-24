---
issue_id: "SF-P1-CORE-188"
name: "0007 misstates QA action items as options"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# 0007 presents two action items of SF-P4-CHKO-131 as alternatives, with quotes that are not verbatim.

## Summary

### Description

docs/decisions/0007-late-payment-refund-sweep.md:26 says the item's action list offered "say the webhook is required in production" or "consider a scheduled sweep", and that the sweep was chosen. The source has one action item containing both, joined by a semicolon, not an either-or: "Say in docs/payments/stripe.md that the webhook is required in production for the automatic refund; consider a scheduled sweep...". The quoted phrases are also shortened.

### Expected behavior

* Every claim in the record is backed by its cited source, or is marked "Inference:".

### Actual behavior

* 0007:26 turns one combined action item into a rejected alternative that the source does not describe as rejected.

### Potential Impact

* Readers take an unsupported or wrong statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Reword 0007:26 to say the item suggested documenting the webhook as required and also considering a sweep, and that the sweep was built; or mark the alternative "Inference:".

## Detail

**Issue classification:** Factual accuracy (decision record).

**Root cause:** 0007:26 turns one combined action item into a rejected alternative that the source does not describe as rejected.

**Evidence:**

- docs/qa/QA-SF-P4-PAYFIX/SF-P4-CHKO-131.md, Action Items, first checkbox.

**Not checked:** None

## History
