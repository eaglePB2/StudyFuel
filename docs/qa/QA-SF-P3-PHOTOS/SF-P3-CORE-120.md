---
issue_id: "SF-P3-CORE-120"
name: Placeholder doc says no network
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The `SfImagePlaceholder` doc comment still says no network images are used.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation / consistency
> - **Observation:** `app/lib/core/components/sf_image_placeholder.dart:5` reads "No network images are used." It is now the fallback of `SfNetworkImage`.
> - **Root Cause:** Comment not updated in commit 7e0fe5a.
> - **Impact:** Misleads the next reader of the design system.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Reword to "Neutral image slot; `SfNetworkImage` falls back to it."
