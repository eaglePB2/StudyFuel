---
issue_id: "PF-P1-CORE-001"
name: PartnerFuel wordmark missing from the partner shell header
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### Open item (known and accepted): the partner shell header has no PartnerFuel wordmark.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing feature, waiting for PO approval
> - **Observation:** `app/pubspec.yaml` has no `flutter_svg`, so the traced `brand/svg/partnerfuel-wordmark-line.svg` cannot be rendered. `brand/README.md` "Not done yet" records it. Not a fail by the brief.
> - **Root Cause:** A new package needs the PO's approval.
> - **Impact:** Partner shell shows the violet theme but not the PartnerFuel logo.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: On PO approval add `flutter_svg` and render `partnerfuel-wordmark-line.svg` in the merchant header, with a semantics label from the SVG title.


> [!check] 2026-12-16 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit d9485ad adds `flutter_svg: ^2.5.1` (`app/pubspec.yaml:52`) with the PO's approval and renders `partnerfuel-wordmark-line.svg` through `SfBrandLogo` in the merchant AppBar (`app/lib/features/merchant_orders/merchant_orders_screen.dart:88-94`), with a "PartnerFuel orders" semantics label. `merchant_shell_test.dart:88-98` pins the asset path and that StudyFuel is absent; tests pass.
> - **Sign-off:**
