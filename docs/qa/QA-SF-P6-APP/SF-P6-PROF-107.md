---
issue_id: "SF-P6-PROF-107"
name: Member since uses phone time zone
type: Wishlist
status: Open
severity: Low
module: "PROF"
---
### The month in the stats line is taken from the device zone, not the server zone the contract sends.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Edge case
> - **Observation:** profile_header.dart:89 uses memberSince.toLocal(); the contract gives member_since in the configured studyfuel timezone (+08:00).
> - **Root Cause:** toLocal() converts the offset away.
> - **Impact:** A student whose phone zone differs sees the previous month around a month change. Rare.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Format with the parsed wall-clock fields, or accept and document.
