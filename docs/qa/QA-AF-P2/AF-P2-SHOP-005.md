---
issue_id: "AF-P2-SHOP-005"
name: Pause until shows time only
type: Wishlist
status: Open
severity: Low
module: "SHOP"
---
### The Shops 'Paused' cell shows 'Until 14:30' with no date, which is wrong for a pause ending on another day.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** ShopResource.php:153 formats `paused_until` as H:i only. A pause until tomorrow reads as later today.
> - **Root Cause:** Format drops the date.
> - **Impact:** Admins misread when a stall reopens.
> - **Action Items:**
>   - [ ] `Backend`: Use 'j M H:i' when the date is not today.
>   - [ ] `Frontend`: None
