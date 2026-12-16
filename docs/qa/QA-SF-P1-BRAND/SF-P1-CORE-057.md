---
issue_id: "SF-P1-CORE-057"
name: Contrast numbers in README and code comments are correct
type: Verification
status: Closed
module: "CORE"
---
### Recomputed WCAG 2.x ratios.
> [!check]  Detailed Verification
> - **Test Case:** #8242FF/white 5.03; on #FAFAFC 4.83; #B592FF on #121316 7.54; #2A0A66 on #B592FF 6.39; #148185/white 4.66; #126F73/white 5.92; #EDE4FF on #1E0052 14.56; #4A25A8 under #EDE4FF 8.08; logo violet #8C52FF/white 4.41, #FF5757/white 3.11, #5CE1E6/white 1.57, #FF3131/white 3.66, plus the on-dark columns.
> - **Result:** Every number in `brand/README.md`, `sf_palette.dart:38` and `AdminPanelProvider.php:55-57` matches, except the rounded "8+" (AF-P1-CORE-113, 7.94). `contrast_test.dart` now runs the partner themes and `accent/surface`.
> - **Conclusion:** Verified.
