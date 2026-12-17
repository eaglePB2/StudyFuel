---
issue_id: "PF-P1-CORE-012"
name: Partner secondary container now violet
type: Verification
status: Closed
module: "CORE"
---
### Fixed: the partner theme no longer leaks the student blue-grey on the Scan tonal button, the selected segment and selected chips.
> [!check]  Detailed Verification
> - **Test Case:** Read `sf_theme.dart:80-81,94-95` and `sf_palette.dart:47-51` (light `#E4DAF9` / `#1B1030`, dark `#3F3558` / `#E9DEFF`). Read `partner_secondary_container_test.dart`, ran it within `flutter test test/core`. Diffed `sf_theme.dart`: only the two lines per scheme and the doc comment changed; `SfColors.partnerLight/Dark` untouched.
> - **Result:** Test passes: student light and dark keep the student `secondaryContainer`; partner light and dark differ from both the student secondary container and the primary container, text over them is at least 4.5:1 (recomputed 13.49 light, 8.79 dark), the selected segment differs from the surface. Status and error colours are unchanged and still pinned by `partner_theme_test.dart` (see PF-P1-CORE-002 in `QA-SF-P1-BRAND`). Closes the open concern of PF-P1-CORE-053 (blue-grey secondary leak) in that report.
> - **Conclusion:** Verified, fixed. The test does not pin the exact violet hexes, only "not the student ones"; acceptable.
