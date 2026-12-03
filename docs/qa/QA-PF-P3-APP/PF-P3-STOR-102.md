---
issue_id: "PF-P3-STOR-102"
name: Device clock skew hides a pause
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### If the phone clock runs ahead of the server, the merchant app shows Taking orders while the server still says paused.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Clock trust
> - **Observation:** partner_store_providers.dart:25-30 (isPaused) compares paused_until with DateTime.now. Case: phone 5 minutes fast, pause 15 minutes: after 10 real minutes the chip says Taking orders and the countdown timer is not armed (pausedUntil returns null, :33), so no refetch corrects it. Students still see Paused.
> - **Root Cause:** The server's paused flag is overridden by a local clock comparison; the contract says the server answer is truth and the app should compute nothing.
> - **Impact:** A merchant with a wrong phone clock misreads the stall state for the last minutes of a pause. Rare, self-correcting on next refetch.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Trust pause.paused from the last response and use the clock only to schedule the refetch at paused_until.
