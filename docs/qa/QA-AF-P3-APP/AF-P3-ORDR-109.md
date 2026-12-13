---
issue_id: "AF-P3-ORDR-109"
name: Refunded shares Collected colour
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### Refunded reuses the Collected badge colour (a recorded `shortcut:`), so only the icon and label tell them apart.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Design system / technical debt (ponytail-debt)
> - **Observation:** app/lib/core/tokens/order_status.dart:33-35 maps refunded to `c.collected` (brandGrey with onGrey). The badge still has text and the Icons.undo icon, and the existing contrast test (app/test/core/theme/contrast_test.dart) covers this pair, so it is accessible. The Widgetbook status badge and overview iterate OrderStatus.values, so the variant appears there automatically.
> - **Root Cause:** No dedicated token was added; the author left a `shortcut:` comment.
> - **Impact:** A Refunded and a Collected card look alike at a glance in the History list.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: If design wants a distinct hue, add a `refunded` SfStatusColor token (light and dark) and extend the contrast test; otherwise keep and close.
