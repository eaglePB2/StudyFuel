---
issue_id: "PF-P2-MENU-109"
name: Second widget class in menu screen file
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### _LowStockBanner is a second widget in the screen file, against the one-widget-per-file rule in CLAUDE.md.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Convention
> - **Observation:** merchant_menu_screen.dart:205-234 defines _LowStockBanner next to MerchantMenuScreen. Every other new widget in the feature has its own file.
> - **Root Cause:** Small helper left inline.
> - **Impact:** Breaks the project rule; no runtime effect.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Move it to menu_low_stock_banner.dart with a const constructor.
