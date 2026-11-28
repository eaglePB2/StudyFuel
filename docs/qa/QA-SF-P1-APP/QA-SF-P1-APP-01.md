---
issue_id: "QA-SF-P1-APP-01"
name: Release Android lacks INTERNET permission
type: Bug
status: Closed
severity: High
module: "CORE"
---
### SF-P1-CORE-001: The main Android manifest has no INTERNET permission, so release builds cannot reach the API.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Functional / release build configuration
> - **Observation:** `uses-permission android.permission.INTERNET` exists only in `app/android/app/src/debug/AndroidManifest.xml:6` and `app/android/app/src/profile/AndroidManifest.xml:6`. `app/android/app/src/main/AndroidManifest.xml` does not declare it (grep for INTERNET in android/app/src returns only debug and profile).
> - **Root Cause:** The Flutter template default was never extended. The dio client (`app/lib/core/api/api_client.dart:25`) and the /health smoke call depend on network access.
> - **Impact:** Every release APK/AAB fails all API calls (mapped to ApiNetworkException) while debug works, so the problem only appears on a release build. Blocks P2 Auth on release builds.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add `<uses-permission android:name="android.permission.INTERNET"/>` to `app/android/app/src/main/AndroidManifest.xml`.

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Commit 1ab4d89 adds the INTERNET uses-permission before the application element at app/android/app/src/main/AndroidManifest.xml:2; regression test app/test/android_manifest_test.dart:6-13 passes.
> - **Sign-off:** 
