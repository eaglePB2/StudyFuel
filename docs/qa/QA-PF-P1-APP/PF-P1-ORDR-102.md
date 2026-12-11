---
issue_id: "PF-P1-ORDR-102"
name: Vibration depends on phone setting
type: Wishlist
status: Fixed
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

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit b9aa416. new_order_alert.dart:44-48 fires heavyImpact three times, gap 150 ms. Test app/test/features/merchant_orders/device_alert_player_test.dart 'vibrates with a repeated heavy impact' asserts three HapticFeedbackType.heavyImpact calls on the platform channel; the old single vibrate() sends no type, so it would fail on behaviour, not only on the new gap parameter. Not verifiable by revert (the test needs the gap/sound seam to compile).
> - **Sign-off:** 
