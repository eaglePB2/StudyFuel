---
issue_id: "PF-P1-ORDR-102"
name: Vibration depends on phone setting
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The alert vibrates through HapticFeedback.vibrate, which on Android is a view haptic that does nothing when the phone's touch-feedback setting is off.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Reliability of the alert
> - **Observation:** new_order_alert.dart:32 uses HapticFeedback.vibrate(). The contract promises sound plus vibration; no VIBRATE permission or Vibrator call exists (AndroidManifest.xml has CAMERA only).
> - **Root Cause:** Flutter haptics go through View.performHapticFeedback, which honours the system touch-vibration toggle. Not verified on a device.
> - **Impact:** On a phone with touch vibration off and media volume low, a noisy kitchen gets no cue.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Decide if a real vibration is needed; if so use a vibration plugin or Vibrator with the VIBRATE permission, and check on a device.
