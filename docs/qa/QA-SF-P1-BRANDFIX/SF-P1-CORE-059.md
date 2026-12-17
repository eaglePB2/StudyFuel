---
issue_id: "SF-P1-CORE-059"
name: README contrast numbers wrong
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### Two ratios in `brand/README.md` do not recompute: AdminFuel red on white is 3.66, not 3.51, and PartnerFuel coral is 3.11 on white and 2.98 on `#FAFAFC`, not 2.98 and 2.85.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation drift
> - **Observation:** README table row "AdminFuel line logo | white | red `#FF3131` | 3.51" recomputes to 3.66 (the earlier QA item SF-P1-CORE-057 and the AdminFuel notes also use 3.66). The "Open, not changed" paragraph says coral is "2.98:1 on white (2.85 on `#FAFAFC`)"; recomputed 3.11 and 2.98. All other figures recompute: cyan 1.57 to 3.21, blue 2.28 to 3.21, green 10.57 / 1.69, violet 4.22, coral on dark 5.97, cyan 10.49, red on dark 4.50, secondary container 13.49 / 8.79. The wrong coral figure makes the PO's decision look worse than it is (it passes 3:1 on white).
> - **Root Cause:** Figures typed by hand, not copied from the tool report.
> - **Impact:** The PO decides on wrong numbers.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Correct the two rows in `brand/README.md`.

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `brand/README.md:39,46,56,59` now read red 3.66 / 3.51 and coral 3.11 white / 2.98 on `#FAFAFC`, matching the recomputed values.
> - **Sign-off:** 
