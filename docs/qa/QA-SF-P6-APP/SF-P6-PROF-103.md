---
issue_id: "SF-P6-PROF-103"
name: iOS photo permission strings missing
type: Wishlist
status: Fixed
severity: Medium
module: "PROF"
---
### Info.plist has no camera or photo-library usage text, so Take photo crashes the app on iOS.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Platform config
> - **Observation:** app/ios/Runner/Info.plist has no NSCameraUsageDescription or NSPhotoLibraryUsageDescription (grep found none). image_picker needs the camera key on iOS or the app is terminated when the camera opens. Android is fine: no extra permission is declared (only INTERNET).
> - **Root Cause:** image_picker was added without the iOS plist keys.
> - **Impact:** Only iOS (a bonus platform per CLAUDE.md), but the first camera tap would crash it and App Store review would reject the build.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add both keys with plain-English reasons, for example: to take your profile photo.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit f024327. app/ios/Runner/Info.plist:50-53 adds NSCameraUsageDescription and NSPhotoLibraryUsageDescription. Config only, no test.
> - **Sign-off:** 
