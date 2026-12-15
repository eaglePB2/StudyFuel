---
issue_id: "SF-P4-CHKO-116"
name: Checkout Total not right-aligned
type: Wishlist
status: Open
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
