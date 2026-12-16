# Impeccable audit: brand theming (PartnerFuel partner shell, AdminFuel panel)

Code-level audit from source and `brand/svg/compare.png` (no device run). Scope: `merchant_orders_screen.dart` header (`SfBrandLogo`), `SfTheme.partnerLight/partnerDark`, `PartnerThemeScope`, `AdminPanelProvider.php` (wordmark, teal primary). Read-only; nothing was changed.

## Audit Health Score (partner shell, Flutter / Android)

| # | Dimension | Score | Key finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Header semantics and logo labels are right; the logo does not follow text scale |
| 2 | Performance | 3 | `app.dart` watches the whole session state, so any session change rebuilds the app root |
| 3 | Appearance & Theming | 3 | Tokens only, both themes first-class; StudyFuel blue wordmark is weak on the dark surface |
| 4 | Platform Conformance | 4 | Predictive back, Material 3 roles and nav untouched; scope always builds a `Theme` |
| 5 | Adaptivity | 3 | Logo is a fixed 28 dp height; fine on phone, never grows on tablet |
| **Total** | | **16/20** | **Good** |

## Findings, by priority

1. **P2, StudyFuel wordmark on the dark surface (student form scaffold, student home).** `#004AAD` is 2.28:1 on `#121316`: the STUDY half nearly disappears in dark mode. The same applies to the PartnerFuel violet (4.22:1) but it holds up. Logos are WCAG-exempt and the PO wants them unaltered, so this is a decision: a light-backed chip behind the logo in dark mode, or a dark-surface logo variant. Not fixed.
2. **P2, AdminFuel cyan wordmark on the white light-mode topbar and login card.** `#5CE1E6` is 1.51:1 on white; the ADMIN half is pale. Same decision as above (the dark panel is fine: 11.8:1).
3. **P3, logo ignores text scale.** At 200% font scale the AppBar grows but the logo stays 28 dp. Acceptable for a logo; note only.
4. **P3, `app.dart:17` watches `sessionProvider` whole** instead of selecting the role; every session change rebuilds `MaterialApp.router`. Use `ref.watch(sessionProvider.select((s) => s.role == UserRole.merchant))`.
5. **P3, no test pins logo semantics** (the merchant header label "PartnerFuel orders", the scaffold logo label). Also PF-P1-CORE-006 in the QA report.
6. **P3, partner theme keeps the blue-grey `secondaryContainer`** (tonal buttons, chips), so a blue-grey tint sits next to the violet. Cosmetic; tint it violet-grey if it bothers the PO.

## Verified good

- Partner light: white on `#8242FF` 5.03:1, accent as text on the surface 4.83:1. Partner dark: `#2A0A66` on `#B592FF` 6.39:1, accent on `#121316` 7.54:1. All pinned by `contrast_test.dart`.
- Status and error colours are identical across roles (`partner_theme_test.dart`).
- Coral and red appear only in the logo files; no UI hex outside `sf_palette.dart`.
- AdminFuel: primary 600 `#126F73` 5.92:1 and 500 `#148185` 4.66:1 with white; 400 `#38DAE0` carries links on dark; danger is untouched Filament red; the favicon uses the label-less icon, the topbar the one-line wordmark at 2 rem.
