---
issue_id: "PF-P1-CORE-002"
name: Status and error colours are identical across roles
type: Verification
status: Closed
module: "CORE"
---
### Same colours for paid, preparing, ready, collected, cancelled and error in student and partner themes.
> [!check]  Detailed Verification
> - **Test Case:** Read `partner_theme_test.dart:20-45`: loops `OrderStatus.values` with `expect(colours(partner), colours(student))` (SfStatusColor has value equality, `sf_colors.dart:19`), then error, onError and `cancelled`, plus that surface, tertiary, green and grey are unchanged. `SfColors.partnerLight/Dark` use `copyWith(accent:)` only. Ran `flutter test test/core/theme`.
> - **Result:** 122 tests passed, including the partner contrast rows (for example partner dark refunded 5.01). `errorContainer` is not pinned, but the partner `copyWith` never touches it.
> - **Conclusion:** Verified. `flutter analyze`: no issues.
