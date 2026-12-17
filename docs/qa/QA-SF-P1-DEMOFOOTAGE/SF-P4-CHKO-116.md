---
issue_id: "SF-P4-CHKO-116"
name: Checkout Total not right-aligned
type: Wishlist
status: Closed
severity: Low
module: "CHKO"
---
### The checkout Total amount sits near the middle of its row instead of the right edge under the right-aligned item prices.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX, layout alignment (checkout, Invoice summary)
> - **Observation:** In footage S03 (`video-studio` S03.mp4, phone take, cart to checkout) the 3-item demo cart shows the line prices RM 8.50, RM 4.00 and RM 6.50 flush right, but the Total `RM 19.00` starts about the middle of the row. Static read of `app/lib/features/checkout/checkout_body.dart:87-94`: the row holds `Expanded(child: Text('Total'))` and `Flexible(child: SfPrice(...))`. Both default to `flex: 1`, so the free space is split 50/50: `Total` takes the left half and the price is placed at the start of the right half, with the unused remainder on its right. The line prices are pushed right by `Expanded` plus a fixed gap in `app/lib/features/checkout/checkout_line_tile.dart:43-45`. The same pair is not mirrored in `order_details_body.dart:154` (not checked here).
> - **Root Cause:** `Flexible` next to `Expanded` shares the free space instead of letting the price hug the right edge (`checkout_body.dart:90`).
> - **Impact:** Low: cosmetic. The amount that matters most is the least aligned with the column above it, so it is harder to scan and add up.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Right-align like the item rows: replace the `Flexible` at `checkout_body.dart:90` with a plain `SfPrice` child (the `Expanded` on `Total` already pushes it right). Check `order_details_body.dart:154` for the same pattern.


> [!check] 2026-12-17 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Checkout: `checkout_body.dart:87-93` now uses `Row(spaceBetween)` with `Flexible(Text('Total'))` and a plain `SfPrice`, so the Total sits on the right edge like the line prices. Cart Subtotal (same pattern, `cart_screen.dart:122-135`) also fixed: `Flexible` label and `Flexible(FittedBox(scaleDown, SfPrice))` in a `spaceBetween` row, so it lines up with the Checkout button and still shrinks at large text. Pinned by new tests: `checkout_screen_test.dart` "the Total amount is right-aligned like the line prices" and `cart_screen_test.dart` "the Subtotal amount is right-aligned with the Checkout button" (both pass). `order_details_body.dart:154` already uses `Expanded` plus a plain `SfPrice`, so it needs no change.
> - **Sign-off:** 
