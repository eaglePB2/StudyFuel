---
issue_id: "SF-P6-PROF-104"
name: Missing tests for in-flight edge cases
type: Wishlist
status: Open
severity: Medium
module: "PROF"
---
### No test covers dismissing the sheet or page during a request, or the real picker limits.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** avatar_sheet_test.dart and edit_profile_screen_test.dart cover success, cancel and server errors well, but not: sheet dismissed mid-upload, page left mid-save, a second tap while busy on the photo rows, or that the real imagePickerProvider passes maxWidth and maxHeight 1024 (profile_providers.dart:17-21; the harness always replaces it, profile_harness.dart).
> - **Root Cause:** The harness always overrides the picker and repo with instant fakes.
> - **Impact:** SF-P6-PROF-101 and 102 went unnoticed; the 1024 limit could be dropped without a failing test.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add Completer-based tests for the in-flight cases; assert the picker arguments by extracting the call or injecting a recording picker.
