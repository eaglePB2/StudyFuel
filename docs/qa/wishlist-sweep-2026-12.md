# Wishlist sweep, 2026-12: spec v1

On 2026-12-10, 125 QA wishlist items were open across `docs/qa/` (SF, PF and AF), and none had ever been closed. Scope agreed with the user on 2026-12-10:
- fix **Tier 1** (correctness and security) and **Tier 2** (verified quick wins);
- QA **triages the rest**: it closes items that are already fixed and leaves one short ranked list.

There are two sessions in parallel, with no shared files:
- **backend**: `backend/`, `e2e/`, backend docs;
- **app**: `app/`.

Every fix needs a test that fails before the fix, unless the item is config-only, and then the item says why. Item IDs are the original QA IDs. No new codes.

## Tier 1: backend
| ID | Problem | Fix |
|---|---|---|
| SF-P4-CHKO-006 | `config/services.php:32` defaults `payment_driver` to `fake`, and the fake driver captures with no network call. A production server missing `PAYMENT_DRIVER` would release food without taking money. | **Fail closed.** No default. The `fake` driver is allowed only when `APP_ENV` is `local` or `testing`. Any other environment without `PAYMENT_DRIVER=paypal` refuses checkout with a clear server-side config error, logged without secrets, and never falls back to fake. Keep local dev and tests working. Test both environments. |
| AF-P2-CORE-004 | Capture does not re-check visibility. A food hidden, or a shop unlisted, between order creation and capture still gets paid for. | First verify the current behaviour, then refuse it: inside the capture lock, before calling the gateway, re-check every item with `visibleToStudents()`. On failure, don't capture (no money is taken), mark the order failed with the existing "item unavailable" error, and restock nothing, since nothing was taken. Test both a hidden food and an unlisted shop. |
| AF-P1-CORE-010 | `InviteController.php:39`: an unknown email skips the hash check, so the response time reveals which emails have invites. | Run a dummy hash check on the unknown-email path so both paths do the same work. Test that the dummy check is called; test the code path, not wall time. |
| AF-P3-PAY-002 | `Refunds.php:25`: a paid order with no `capture_id` hides the Refund button with no explanation. | On the order view, show why the order can't be refunded: "This order can't be refunded here: no PayPal capture was recorded. Refund it in the PayPal dashboard." The service rule stays the same. Test the message. |
| AF-P2-SHOP-003 | Partner deactivation overwrites an admin's hide reason with "Partner account deactivated". | Keep an existing admin hide reason; set the deactivation reason only when the shop wasn't already hidden by an admin. Reactivating the partner doesn't relist a shop an admin hid. Check that this matches AF-P2's "List again" flow. Test it. |
| SF-P1-CORE-022 | `backend/docker/php-dev.ini:5` sets opcache `validate_timestamps=0` in **dev**, so edited PHP keeps running stale code until a restart. This cost time in AF-P3. | Set `validate_timestamps=1` in the dev ini only. Config only, so no test. Note it in the README or dev docs if a restart rule is written there. |

## Tier 2: backend
| ID | Fix |
|---|---|
| AF-P4-DASH-003 | `DashboardDemoSeeder.php:53` calls `mt_srand`, which reseeds the global random generator for everything after it. Use a local seeded `Random\Randomizer`. |
| SF-P6-PROF-009 | Add `ext-exif` to `composer.json` `require`, if the image code uses exif and the Docker image has it. Otherwise record why not. |
| AF-P3-ORDR-004 | Refunded orders still send `ready_at`. Verify, then drop it or document it in the contract doc. |
| AF-P4-DASH-004 | Pin the AF-P4 indexes (a migration test) and the dashboard's nav position (a panel test). |

## Tier 1: app
| ID | Problem | Fix |
|---|---|---|
| AF-P3-ORDR-002 | A refunded order with no `refund` object shows no notice, and a malformed `refund.at` throws. | Parse leniently: if `at` is bad or missing, show "Refunded: {reason}" or just "Refunded". It must never throw. Widget test each case. |
| PF-P1-ORDR-107, SF-P6-PROF-103 | `app/ios/Runner/Info.plist` has no usage keys, so iOS kills the app the first time it uses the camera (QR scan) or the photo library (image pick). | Add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` (and `NSPhotoLibraryAddUsageDescription` only if the app saves images), with short user-facing text. Config only. iOS is a bonus platform, but the crash is certain. |

## Tier 2: app
| ID | Fix |
|---|---|
| AF-P2-FOOD-001 | `menu_food_row.dart:37-40` makes screen readers announce both status phrases. Make it announce one, and add a semantics test. |
| PF-P1-ORDR-102 | `new_order_alert.dart:32`: `HapticFeedback.vibrate` is weak or does nothing on many Android devices. Use a stronger pattern that fits the existing alert and keep it testable. |
| PF-P2-MENU-108 | `menu_food_row.dart:53`: `Image.network` decodes full-size images for a small thumbnail. Add `cacheWidth`/`cacheHeight` sized for the device pixel ratio. |
| SF-P6-PROF-106 | `theme_mode_notifier.dart` imports the cart provider and writes to storage unguarded. Remove the cross-feature import and guard the write. |
| AF-P3-ORDR-001 | Hide the rate button for refunded orders in the app too, and make its test real; QA found it proved nothing. |
| SF-P5-ORDR-103, PF-P1-ORDR-105 | Silent poll failures and a silent alert failure (both `shortcut:` comments). Show the existing stale-data or offline cue on a poll failure, and log the alert failure in debug. Remove the shortcut comments once they're handled. |

## Triage (QA, after the fixes)
Each session's qa-reviewer runs in **reaudit** mode on the items this session touched, plus the open items whose code lives in its area (backend or app).
1. For every Tier 1 and Tier 2 item, set its finding file `status: Fixed`, with the commit and the test that proves it.
2. Re-check each remaining open item against current code:
   - already fixed → `Fixed`, with file:line evidence;
   - otherwise leave it `Open`.
   Known already fixed: SF-P4-CART-007 (`CheckoutQuoter.php:29` uses `visibleToStudents()`), AF-P1-STUD-006, AF-P1-AUDT-003, SF-P3-FOOD-002, the axe-coverage items AF-P1-CORE-008, AF-P2-CORE-007, AF-P3-CORE-001 and AF-P4-CORE-001, and probably SF-P5-ORDR-117.
3. Write `docs/qa/wishlist-remaining-<backend|app>.md`: the items still open, ranked by user impact, each with ID, one line, effort (S/M/L) and file:line.

## Rules for both sessions
- No behaviour change beyond the items listed. A fix that turns out bigger than its row (more than about 2 h) is reported back, not done.
- Never print or edit the secrets in `backend/.env`. Never read from, copy from or quote `legacy/`. Don't push or merge.
