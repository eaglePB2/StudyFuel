---
issue_id: "PF-P1-ORDR-103"
name: Scanner reads codes under typed sheet
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### While the typed-code sheet is open the camera keeps scanning, so a scan can start a handover underneath it and the typed code is then silently dropped.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Edge-case race
> - **Observation:** merchant_scan_screen.dart:100-103 _typeCode does not set _stopped; _submit at :107 returns early when _stopped is already true, so a typed code submitted while a scanned one is in flight is ignored with no message.
> - **Root Cause:** Only _submit sets _stopped; opening the sheet does not.
> - **Impact:** A QR held in view while the cook types gives two result sheets or a lost typed code. Rare; the server stays correct (a second handover answers already_collected).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Set _stopped (or ignore _onCode) while the sheet is open and restore it if the sheet is dismissed. Add a widget test.
