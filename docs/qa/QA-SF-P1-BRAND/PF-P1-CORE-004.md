---
issue_id: "PF-P1-CORE-004"
name: No brand text logos left in app/lib
type: Verification
status: Closed
module: "CORE"
---
### Every brand text used as a logo in `app/lib` is replaced by `SfBrandLogo`.
> [!check]  Detailed Verification
> - **Test Case:** Grep of string literals `Studyfuel|StudyFuel|PartnerFuel` in `app/lib`. Remaining hits are not logos: `app.dart:19` MaterialApp `title` (metadata), `admin_placeholder_screen.dart:11` placeholder heading `Studyfuel` (heading, note only), `auth_repository.dart:11,23` device name `Studyfuel app` (API payload), `merchant_scan_screen.dart:26,39,142` user messages ("Not a StudyFuel pickup code", camera rationale), `sf_brand.dart:3-4` the brand labels, `merchant_orders_screen.dart:91` the semantics label.
> - **Result:** The three logo sites (`sf_form_scaffold.dart:91-97`, `home_screen.dart:32`, `merchant_orders_screen.dart:88-94`) now use `SfBrandLogo`; no `Text` logo remains.
> - **Conclusion:** Verified. The placeholder heading and MaterialApp title are headings and metadata, noted only.
