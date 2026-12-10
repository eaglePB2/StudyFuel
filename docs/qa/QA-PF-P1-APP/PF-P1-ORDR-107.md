---
issue_id: "PF-P1-ORDR-107"
name: iOS camera usage text missing
type: Wishlist
status: Fixed
severity: Low
module: "ORDR"
---
### ios/Runner/Info.plist has no NSCameraUsageDescription, so the scanner would crash on iOS when the camera first starts (iOS is a bonus platform).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Platform config (same family as SF-P6-PROF-103)
> - **Observation:** grep of app/ios/Runner/Info.plist finds no camera key; mobile_scanner and permission_handler need it (and the PERMISSION_CAMERA Podfile macro). Android is configured (AndroidManifest.xml:3-5).
> - **Root Cause:** iOS was not touched.
> - **Impact:** No effect on the Android-first release; an iOS build would terminate on camera access.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add NSCameraUsageDescription ('StudyFuel uses the camera only to scan pickup codes') and the Podfile macro when iOS work starts.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit f024327. app/ios/Runner/Info.plist:50-51 adds NSCameraUsageDescription. Config only, no test. Caveat: the spec also named a PERMISSION_CAMERA Podfile macro for permission_handler; app/ios has no Podfile in the repo, so add the macro when it is generated.
> - **Sign-off:** 
