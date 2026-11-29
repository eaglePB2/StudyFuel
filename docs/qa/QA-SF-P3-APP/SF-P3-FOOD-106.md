---
issue_id: "SF-P3-FOOD-106"
name: 404 depends on the not_found code
type: Wishlist
status: Open
severity: Low
module: "FOOD"
---
### The friendly not-available page appears only if the 404 body carries code not_found.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness
> - **Observation:** app/lib/features/browse/browse_messages.dart:33 checks e.code == 'not_found'; app/lib/core/api/api_client.dart:_fromStatus maps a 404 to ApiUnknownException with the body code and no status.
> - **Root Cause:** Detection uses the body code only, not the HTTP status.
> - **Impact:** A 404 without a JSON code (proxy, route miss) shows a generic error with Try again instead of the friendly state.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Keep the code check and also carry the status in ApiUnknownException so a bare 404 counts.
