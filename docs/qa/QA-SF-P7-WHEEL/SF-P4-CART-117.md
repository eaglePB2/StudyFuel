---
issue_id: "SF-P4-CART-117"
name: Added to cart snackbar never expires
type: Bug
status: Closed
severity: Medium
module: "CART"
---
### The "Added to cart" / "Cart updated" snackbar never auto-dismissed and covered Checkout on the Cart tab.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** UI behaviour (Flutter `SnackBar.persist` default)
> - **Observation:** `add_to_cart_bar.dart` shows a `SnackBar` with a "View cart" action. Flutter's `SnackBar.persist` defaults to true when an action is present, so the duration is ignored and the bar stays until dismissed. After switching to the Cart tab it sat over the Checkout button.
> - **Evidence:** Behaviour per Flutter docs; the new test `add_to_cart_bar_test.dart` ("the snackbar expires, is not persistent, has a close icon") fails against the old code (persist true, still visible after 4 s). No screenshot (no emulator).
> - **Root Cause:** Missing `persist: false`, and the shell never cleared messages on tab change.
> - **Impact:** Checkout button hidden or hard to reach until the student found the bar. Medium.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: `persist: false`, 4 s duration, close icon, and clear snackbars on tab switch (done, see callout).


> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `add_to_cart_bar.dart:81-84` sets `persist: false`, `duration: 4 s`, `showCloseIcon: true`; `student_shell.dart:26-30` calls `ScaffoldMessenger.of(context).clearSnackBars()` when `i != index` (re-tapping the current tab keeps it). Checked: (a) the "View cart" action is untouched and still navigates (existing action test passes); it does not go through `onSelect`, so it is not cleared first. (b) Other shells (partner, admin) use their own shell widgets, so they are unaffected; the messenger is the app-wide one but only a student tab switch clears it. (c) Clearing on tab switch only affects snackbars: payment and error banners in checkout use inline `SfInlineBanner` (`checkout_body.dart:122`), not snackbars. The remaining student-side snackbars (cart screen undo at `cart_screen.dart:54`, "Profile saved" at `edit_profile_screen.dart:76`, photo sheet at `sf_photo_sheet.dart:45`) are short-lived and low-value if a student leaves the tab, so dropping them is acceptable. (d) Close icon: Flutter's built-in close `IconButton` has a default 48 dp target and the "Close" tooltip/semantic label. New tests: `add_to_cart_bar_test.dart` (expires, not persistent, close icon dismisses) and `student_shell_test.dart` (tab switch clears) pass.
> - **Sign-off:** 
