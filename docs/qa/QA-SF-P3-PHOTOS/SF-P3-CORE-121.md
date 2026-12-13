---
issue_id: "SF-P3-CORE-121"
name: Duplicate PendingImage classes
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The same `PendingImage` class is copied in the test fakes and the Widgetbook support file.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Refactoring (ponytail-review, lean: merge)
> - **Observation:** `app/test/support/image_fakes.dart:17-27` and `app/widgetbook/lib/support/demo_photo.dart:18-28` hold identical `PendingImage` classes; the 1x1 PNG base64 is also copied in both.
> - **Root Cause:** The widgetbook package cannot import `test/`, so it was copied.
> - **Impact:** Two copies to keep in sync. Low risk. Also, `SfNetworkImage` has no persistent cache (plain `NetworkImage`), so photos refetch on every cold start; acceptable until image volume grows (no new dependency was allowed).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Optional: export the demo helpers once (for example from `lib/` under a `testing` folder) and import them in both places.

> [!check] 2026-12-13 Re-Audit
> - **Status:** Still open
> - **Resolution:** Intentionally left open by the builder (Low wishlist). `app/test/support/image_fakes.dart:17-27` and `app/widgetbook/lib/support/demo_photo.dart:18-28` still hold the duplicate `PendingImage`. Does not block PASS.
> - **Sign-off:** 

