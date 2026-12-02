---
issue_id: "SF-P6-PROF-101"
name: Photo upload loses session update
type: Bug
status: Closed
severity: Medium
module: "PROF"
---
### If the photo sheet is dismissed while the upload runs, the server saves the photo but the app never updates the session, so the header keeps the old photo.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** State handling / async after dispose
> - **Observation:** avatar_sheet.dart:61-64 and :69-70 call ref.read(...) after an await with no mounted check. The sheet is dismissible during upload (showAvatarSheet at :12 has no PopScope and isDismissible is not false; only the rows are disabled, :84). flutter_riverpod 3.5.0 throws StateError from ref.read on an unmounted ConsumerState (consumer.dart:469-475, also in release). The throw lands in the catch at :46, which swallows it when not mounted (:47). Sequence: pick a photo, tap outside the sheet or swipe it down while the progress bar shows, the upload returns 200.
> - **Evidence:** Static trace plus the Riverpod source above. Not executed: QA may not add tests to app/test. No existing test dismisses mid-upload (avatar_sheet_test.dart).
> - **Root Cause:** ref is used after the awaited upload without checking mounted; the session update is tied to the widget life, not to the finished request.
> - **Impact:** The photo is stored on the server (old file deleted) but SessionNotifier.updateUser (session_notifier.dart:77) is never called, so Profile shows the old photo or initials until the next login or /me. No error is shown. Remove photo has the same gap.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Take the session notifier and repo with ref.read before the first await and use those locals after it, or make the sheet non-dismissible while busy (PopScope canPop: !_busy). Add a widget test that dismisses the sheet during a pending upload and expects the session to hold the new avatar_url.

> [!check] 2026-12-02 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** avatar_sheet.dart:58-73 now reads the repo and session notifier with ref.read before the first await (:61-62 in _pick, :68 in _remove) and uses the locals after it, so a dismissed sheet still calls updateUser. Regression test "sheet dismissed mid-upload still updates the session avatar" (avatar_sheet_test.dart) was proven real: with the fix reverted it fails, with the fix restored it passes. No new regression found: snackbar and pop remain behind the mounted check.
> - **Sign-off:** 
