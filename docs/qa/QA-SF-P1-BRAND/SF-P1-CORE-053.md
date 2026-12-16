---
issue_id: "SF-P1-CORE-053"
name: Partner theme keeps blue-grey secondary colours
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### Under the violet theme the secondary family is still the student blue-grey.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Visual consistency
> - **Observation:** `app/lib/core/theme/sf_theme.dart:73-96` overrides only the primary family. `secondaryContainer` (#DDE3F5 light, #3E4759 dark) is used by `sf_chip.dart:46`, `sf_inline_banner.dart:35` and `sf_image_placeholder.dart:32`, so selected chips and info banners in the partner shell carry a blue tint next to violet.
> - **Root Cause:** The brief and README say only primary and accent change; secondary was left as is.
> - **Impact:** Mild brand mismatch on partner screens; contrast is unaffected. Not seen on a device (static finding, partner screens were not run by me).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Decide with the PO: keep (neutral enough) or give `secondaryContainer` a violet-grey and add it to contrast_test.
