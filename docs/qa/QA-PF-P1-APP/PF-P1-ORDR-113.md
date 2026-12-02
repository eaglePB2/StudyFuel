---
issue_id: "PF-P1-ORDR-113"
name: Camera permission, denial path, manifest
type: Verification
status: Closed
module: "ORDR"
---
### Rationale, denial, permanent denial and the Type-code escape; AndroidManifest.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_scan_screen.dart:57-180 and camera_access.dart; tests merchant_scan_screen_test.dart:41-120 and android_manifest_test.dart.
> - **Result:** Rationale before the first request, Allow camera after denial, Open settings after permanent denial, re-check on resume (:58-63); Type code instead (56 dp) is always on screen. Manifest declares CAMERA and uses-feature camera required=false (AndroidManifest.xml:3-5). A camera start failure shows the type-code message (scanner_view.dart:55-64).
> - **Conclusion:** The cook is never stuck (iOS key in ORDR-107).
