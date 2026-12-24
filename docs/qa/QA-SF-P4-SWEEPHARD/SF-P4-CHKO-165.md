---
issue_id: "SF-P4-CHKO-165"
name: "Imports out of alphabetical order"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# Two files add `use` lines out of alphabetical order, which Laravel Pint's default ruleset normally rewrites.

## Summary

### Description

OrderCapture.php:7 puts `RefundOutcome` before `PaymentStatus`; StripeGateway.php:9 puts `Stripe\ErrorObject` after `Stripe\Exception\ApiErrorException`. Pint was not run (no local PHP, Docker not allowed this round), so this is a guess from the default `ordered_imports` rule.

### Expected behavior

* `pint --test` passes.

### Actual behavior

* Order differs from the alphabetical order in both files.

### Potential Impact

* A formatter run will produce an unrelated diff later.

### Suggested Action Items

- [ ] `Backend`: Run `pint` and commit the result.

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Style.

**Root cause:** Imports added by hand.

**Evidence:**

* OrderCapture.php:5-8, StripeGateway.php:8-10.

**Not checked:** Pint not run; no pint.json in backend/ (default ruleset assumed).

## History

- 2026-12-24: Fixed by hand in OrderCapture.php and StripeGateway.php. Pint (in `vendor/bin`) was run on the changed backend files, default ruleset.
