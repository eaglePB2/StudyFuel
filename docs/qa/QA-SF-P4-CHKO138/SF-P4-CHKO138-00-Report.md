---
phase: "P4"
module: "CHKO"
date: "2026-12-22"
auditor: "Ian"
bugs: 0
wishlists: 3
passes: 4
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P4 Cart & Checkout — Checkout (amount_too_small and payment_refunded)

**Verdict: PASS.** Audit of the uncommitted diff on claude/chko-138-payment-errors-ca2adb (8 files, base 46a6f90). amount_too_small at order create now carries the server's minimum_sen, shows a banner with the amount and a Back to cart button, turns Pay off and clears itself once the total reaches the minimum. No minimum is hard-coded. payment_refunded is now covered by a test. No bugs. SF-P4-CHKO-138 is Closed. Three Low wishlist items: a stale minimum notice can keep Pay off, a missing minimum_sen still offers a useless retry, and docs/api/checkout-v1.md:94,102 is out of date.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-139](SF-P4-CHKO-139.md) | A stored minimum notice keeps Pay disabled if the server minimum later drops. | Low | None |
| [SF-P4-CHKO-140](SF-P4-CHKO-140.md) | When amount_too_small arrives without minimum_sen, the app shows Try again, which can only fail. | Low | None |
| [SF-P4-CHKO-141](SF-P4-CHKO-141.md) | docs/api/checkout-v1.md says the app maps amount_too_small to its own copy; it now uses minimum_sen. | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P4-CHKO-142](SF-P4-CHKO-142.md) | Repository turns amount_too_small plus minimum_sen into AmountTooSmallException |
| [SF-P4-CHKO-143](SF-P4-CHKO-143.md) | Banner with the amount, Pay off, no retry, Back to cart works |
| [SF-P4-CHKO-144](SF-P4-CHKO-144.md) | Warning and Pay lock clear when the total reaches the minimum |
| [SF-P4-CHKO-145](SF-P4-CHKO-145.md) | payment_refunded shows refund copy with no retry |

## 4. Scope and method

- Files: checkout_body.dart, checkout_messages.dart, checkout_pay_bar.dart, checkout_repository.dart, payment_notifier.dart, payment_state.dart, plus checkout_repository_test.dart and payment_flow_test.dart (uncommitted, base 46a6f90). Under 200 lines of lib change, so no second pass.
- Tests run by QA: `flutter test test/features/checkout` 152 passed, 0 failed; `flutter analyze lib/features/checkout` no issues. The builder reports full suite 1755 passed (not rerun).
- Design system: SfBanner, SfButton (outlined, fullWidth), SfPrice.format, SfSpacing used; no raw widgets or magic numbers.
- Closed in this round: [SF-P4-CHKO-138](../QA-SF-P4-PAYFIX/SF-P4-CHKO-138.md). Followups file ~/.claude/followups/studyfuel.md holds no number above 138.
- Accessibility: Flutter app, no axe spec applies; the new banner reuses SfBanner and SfButton.

## 5. Not checked

Emulator or device run; screen-reader behaviour of the new button; a real Stripe 422 (the app test uses a fake repository, the contract is docs/api/checkout-v1.md:94).

## 6. Re-audits

None.
