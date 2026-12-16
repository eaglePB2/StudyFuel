---
issue_id: "PF-P1-CORE-005"
name: Merchant header keeps a header semantic
type: Verification
status: Closed
module: "CORE"
---
### The merchant Orders AppBar still exposes a header semantic and the logo carries a label.
> [!check]  Detailed Verification
> - **Test Case:** Read `merchant_orders_screen.dart:88-94`: `Semantics(header: true, label: 'PartnerFuel orders', excludeSemantics: true, child: SfBrandLogo(...))`. `SfBrandLogo` passes `semanticsLabel: brand.label` to `SvgPicture.asset` (`sf_brand_logo.dart:28-30`); `sf_brand_logo_test.dart:31-32` pins it. Student home: the AppBar title wrapper in Flutter already marks the title as a header, so `home_screen.dart:32` keeps a header with label "StudyFuel".
> - **Result:** Screen readers hear "PartnerFuel orders" once (inner SVG label excluded, no double read) as a header; the previous plain "Orders" title was a header too, so the cue is kept and now names the brand.
> - **Conclusion:** Verified by code reading; no semantics test exists (see PF-P1-CORE-006).
