---
issue_id: "PF-P1-CORE-013"
name: PartnerFuel coral just under 3:1 on light
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### On the light theme the PartnerFuel coral letters ("PARTNER") are 2.98:1 on `#FAFAFC`, just under the 3:1 bar; on white they pass at 3.11.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / brand contrast (known, reported by the builder, PO's call)
> - **Observation:** `#FF5757`: 3.11 on white, 2.98 on `#FAFAFC` (the AppBar surface of `merchant_orders_screen.dart:93`), 5.97 on dark. Recomputed. `brand/README.md` states "2.98:1 on white (2.85 on #FAFAFC)", which is wrong (see SF-P1-CORE-059). The variants tool treats 3.2 as its minimum, so this colour would have been darkened had a light job existed.
> - **Root Cause:** No `-on-light` job for the app logos.
> - **Impact:** Slight under-miss on the main partner header in light mode.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: PO to decide: darken the coral for light, or accept.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged by design; left to the PO. Wishlist, does not block.
> - **Sign-off:** 
