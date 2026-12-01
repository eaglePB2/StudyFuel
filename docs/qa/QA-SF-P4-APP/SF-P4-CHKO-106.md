---
issue_id: "SF-P4-CHKO-106"
name: Web view setState after dispose
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### PaymentWebView's progress callback calls setState without a mounted check, and the navigation delegate has no scheme restriction.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness
> - **Observation:** payment_web_view.dart:43 onProgress: (p) => setState(...). When the return URL is caught the screen swaps the web view for the progress view and the widget is disposed, but the controller and its delegate stay alive, so a late progress event hits setState on a disposed State (assertion in debug). The delegate (lines 37-45) lets every non-return/cancel URL load, so a non-http scheme such as intent:// would be handed to the platform.
> - **Root Cause:** Missing mounted guard; the navigation delegate only watches the two URLs.
> - **Impact:** Debug-only error, or a swallowed exception in release; scheme handling is a hardening point.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Guard with if (mounted); prevent navigation to non-http(s) schemes in onNavigationRequest.
