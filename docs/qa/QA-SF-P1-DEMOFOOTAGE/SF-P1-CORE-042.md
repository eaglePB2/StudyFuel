---
issue_id: "SF-P1-CORE-042"
name: Other drivers have no stale finders
type: Verification
status: Closed
module: "CORE"
---
### S01-S14 against the rebased app (new cart, pickup text, partner ASAP pill).
> [!check]  Detailed Verification
> - **Test Case:** Grepped every string and key the drivers use against `app/lib`: 'Subtotal', 'Checkout', 'View cart', 'Added to cart', 'Opening hours', 'Payment successful', 'Start preparing', 'Mark ready', 'Hand over', 'Handed over', 'Scan pickup code', 'New order', 'Save rating', 'Revenue by day', '7 days', 'Off menu', 'Paused · until', 'New orders', keys `food-save`, `food-price`, `pause-card-button`, `pause-15`, tabs Menu/Orders/Cart/Store/Sales. Checked the seeded orders: `pickup_at` is never set (column nullable, `2026_12_13_100000_add_pickup_slots.php:14`), so the order screens show 'Ready around' and the partner card the 'ASAP' pill (`merchant_orders_screen.dart:258`).
> - **Result:** Every finder still exists. The new 'ASAP' pill and 'Pickup at' texts do not collide with any driver finder (no driver looks for 'ASAP' or 'Pickup'), and 'Checkout' is tapped once, on the cart, before the checkout title exists. The footage.md note 'Orders are ASAP' for S09/S10 is true. Not run (no emulator).
> - **Conclusion:** Verified statically; no stale finder.
