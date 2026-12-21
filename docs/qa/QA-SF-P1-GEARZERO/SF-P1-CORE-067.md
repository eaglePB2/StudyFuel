---
issue_id: "SF-P1-CORE-067"
name: README licence scope stated as fact
type: Wishlist
status: Closed
severity: Low
module: "CORE"
---
### README says personal or diploma-project use is covered by the free licence, which goes beyond the quoted licence text.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation accuracy
> - **Observation:** `brand/README.md` (Lettering and font licence, third bullet) states "Personal / diploma-project use is covered by the free licence." The quoted licence line only says "Free - Personal use". Also "Gearzero's A has no crossbar" is unverified by me (font absent).
> - **Root Cause:** Interpretation written as a licence fact.
> - **Impact:** Low; the required statement (commercial use needs the commercial licence, designer Hizkia Typia Nesia, Fontria, licence text quoted, .otf never committed) is present and correct.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Reword to "The free licence covers personal use; whether this project counts is the PO's call", or drop the diploma claim.

> [!check] 2026-12-18 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** `brand/README.md:40` now says the font's README only states "Free - Personal use" and that whether this project counts as personal is the PO's call; the diploma claim is gone.
> - **Sign-off:** 
