---
issue_id: "PF-P3-STOR-103"
name: Orders chip takes a permanent row
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### The pause chip sits in AppBar.bottom, a full extra 48 dp row above the queue, instead of trailing in the app bar as the design brief says.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX deviation from brief
> - **Observation:** merchant_orders_screen.dart:89-99 uses PreferredSize(Size.fromHeight(48)) under the title. The builder had to enlarge the test viewport (merchant_orders_screen_test.dart:162-165) because the list lost room. On a small phone at 100% text the queue loses about 48 dp.
> - **Root Cause:** A chip that needs 48 dp height and a long label ('Paused · until 14:30') does not fit beside the title and the two action icons.
> - **Impact:** Fewer order cards visible without scrolling on a busy counter. Functional, readable at 200% (tested).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Optional: fold the chip into the title row when width allows, or accept and update the brief.
