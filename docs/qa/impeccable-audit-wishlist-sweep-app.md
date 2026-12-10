# Impeccable audit: wishlist sweep (app), native Android Flutter

Date 2026-12-10. Command: `impeccable audit` (code-level; no emulator, no goldens). Scope: only screens whose look changed in `git diff e2bc0e3..HEAD -- app/lib`:
1. Refunded-order notice fallback: `order_refund.dart`, `order_details_body.dart`, `orders_screen.dart` ("Refunded" label).
2. Merchant menu food row: `menu_food_row.dart` (status semantics, thumbnail).

PRODUCT.md read (Operate mode; students one-handed and hurried, merchants glancing at a busy counter). No DESIGN.md. Other changed files in the diff (alert haptics, theme-mode guard, cart, FAQ repo) have no visual change and are out of scope. Nothing was fixed or committed.

## Score: 17 / 20 (Good)

| # | Dimension | Score | Why |
|---|-----------|-------|-----|
| 1 | Accessibility | 4 | Refund notice is a live-region banner with real text; the food row reads one status phrase, switch and overflow stay separate 48 dp nodes |
| 2 | Performance | 4 | Thumbnail now decoded at display size (closes the earlier P2); parsing is cheap |
| 3 | Appearance & Theming | 3 | Tokens only, no raw colours; refund banner reuses the generic `info` variant, and the list label and detail notice disagree in one edge case |
| 4 | Platform Conformance | 4 | M3 Card, Switch, PopupMenuButton, banner; nothing off-platform |
| 5 | Adaptivity | 2 | Not re-verified at 2.0x text or on tablet: name still one line (earlier P2 unchanged), refund notice and label wrap behaviour unproven by a test |
| | **Total** | **17/20** | Good |

Dimension 5 is scored low only because the changed code leaves the earlier one-line-name P2 in place and adds no test for long refund reasons; nothing new is broken.

## Findings

- P0: none.
- P1: none.
- P2 (2)
  1. Orders list label disagrees with the detail notice when a refunded order has no `refund` object: `orders_screen.dart:146-159`. `_timeLabel` only says "Refunded" when `o.refund != null`; a summary with status `refunded` but `refund == null` (exactly the case the detail fallback was added for) falls through to "Collected ...", "Ready around ..." or an empty string, beside a "Refunded" status chip. Recommendation: test `o.status == OrderStatus.refunded` first and return `'Refunded'` (with the date when `refund?.at` is known).
  2. Thumbnail is squashed if the source is not square: `menu_food_row.dart:61-62`. `cacheWidth` and `cacheHeight` both set use `ResizeImagePolicy.exact`, which resizes to exactly 56 x 56 px-scaled before `BoxFit.cover` runs, distorting any non-square image. Safe only while the server guarantees square crops (PRODUCT.md says "square-cropped"). Recommendation: pass `cacheWidth: px` only, or wrap in `ResizeImage(..., policy: ResizeImagePolicy.fit)`.
- P3 (3)
  1. Refund notice has no amount and uses the neutral `info` variant: `order_details_body.dart:109-116`. For a money event the student cannot see how much came back or where. Consider adding the total (already on the order) once the product decides the copy; not a defect today.
  2. Refund notice with no date and no reason reads just "Refunded" (`order_details_body.dart:161-166`), duplicating the status chip directly above it. Acceptable as a fallback; could say "Refunded to your original payment" if that is true for the PayPal gateway (confirm before adding).
  3. Admin-hidden food while the stall switch is on: the row now speaks "hidden by admin" (`menu_food_row.dart:39-43`), consistent with the visible badge, but the separate switch node still reads "On the menu: <name>" (`menu_food_row.dart:154-155`) and is on. Two nodes say opposite things. Consider a switch label of "Stall switch" state or a hint "hidden by admin".

## What is good (keep)

- Refund fallback is lenient by design: bad or missing `at`/`reason` never fails the page (`order_refund.dart:7-20`); the notice always appears for a refunded status instead of silently vanishing.
- `_refundNotice` builds the sentence by parts, no dangling ": " when the reason is empty (`order_details_body.dart:161-166`).
- Rating prompts are suppressed on refunded orders (`order_details_body.dart:193-195`), removing a misleading affordance.
- Food row spoken label now has exactly one status phrase; off-menu rows dim with the AA secondary text colour, not opacity (opacity only on the image).
- Thumbnail decode size follows device pixel ratio (`menu_food_row.dart:52`), cutting memory on long menus.
