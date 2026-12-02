---
issue_id: "PF-P2-MENU-106"
name: Filter change keeps old rows; errors say Offline
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### After a chip or search change the old rows stay with no loading cue, and any refresh failure (403, 500, 429) shows 'Offline, pull down to retry'.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / feedback
> - **Observation:** partner_menu_providers.dart:285-296 sets the filter and calls refresh without clearing items or flagging loading, so rows of the previous filter sit under the new chip until the answer lands (and stay if it fails). merchant_menu_screen.dart:97-109 shows one fixed Offline text for any s.error.
> - **Root Cause:** No per-refresh loading flag, and the banner text does not use PartnerMenuMessages.messageFor.
> - **Impact:** A failed filter switch shows the wrong rows under the selected chip with a misleading Offline message when the server is the problem.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Show a thin progress bar while a refresh runs, and use messageFor(error) in the banner (or say Offline only for ApiNetworkException).
