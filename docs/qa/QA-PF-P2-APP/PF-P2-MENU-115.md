---
issue_id: "PF-P2-MENU-115"
name: Router guard and refresh rule; AvatarSheet unchanged
type: Verification
status: Closed
module: "MENU"
---
### Merchant-only form routes, the router refresh rule and the shared photo sheet extraction.
> [!check]  Detailed Verification
> - **Test Case:** Read the diff of app_router.dart, routes.dart, avatar_sheet.dart and sf_photo_sheet.dart plus redirect.dart; ran profile_screen_test.dart, merchant_shell_test.dart and sf_photo_sheet_test.dart.
> - **Result:** Routes /merchant/menu/new and /merchant/menu/:id/edit sit under /merchant, which redirectFor allows only for the merchant role, so students and admins are redirected. A malformed id gives the Food-not-found page. The router still refreshes only when redirectInputsChanged is true (app_router.dart:47-50 unchanged). AvatarSheet keeps its behaviour: same tiles, 56 dp rows, progress bar, busy lock, stay-open on a cancelled picker, the Photo updated/removed snackbars and the avatar field error; the dismissed-sheet rule still holds because ref reads happen before the first await. Remaining gap: MENU-107.
> - **Conclusion:** Works.
