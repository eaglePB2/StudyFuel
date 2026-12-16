# Brand assets

Three brands, one app. Students use **StudyFuel**, merchants use **PartnerFuel** (the role is picked by the account after login),
admins use **AdminFuel** (the Filament panel at `/admin`). The launcher icon and store identity stay StudyFuel.

## Files

| File | What |
|---|---|
| `source-png/<brand>-{mark,wordmark}-{transparent,white,profile}.png` | The originals from the PO. `-transparent` is the tracing source; `-white` has a white background and traces badly. |
| `svg/<brand>-mark.svg` | Mark (`SF` / `PF` / `AF`) with its small label. |
| `svg/<brand>-wordmark.svg` | Wordmark with its small second line (`-STUDYFUEL-`). |
| `svg/partnerfuel-mark-icon.svg`, `svg/adminfuel-mark-icon.svg` | Mark without the small label: legible at favicon size. |
| `svg/<brand>-wordmark-line.svg` | Wordmark without the second line: one-line logo for headers (the AdminFuel topbar). |
| `svg/compare.png` | Source PNG next to the traced SVG, on white and on dark. |
| `studyfuel-mark.svg`, `studyfuel-mark-icon.svg` | The earlier hand-drawn StudyFuel mark (no label, 2.4 KB). **Kept**: it is smoother than a trace, and `studyfuel-mark-icon.svg` is the source of the launcher-icon PNGs (`app/assets/branding/README.md`); `backend/public/brand/studyfuel-mark.svg` is a copy. `svg/studyfuel-mark.svg` is the traced version with the label. |
| `studyfuel-mark-compare.png` | Comparison sheet of the hand-drawn mark. |

Sizes (bytes): see `ls -l brand/svg`. Marks are 11-15 KB, wordmarks 20-27 KB, icons and lines 6-15 KB; all are plain paths plus
`linearGradient`s, with no raster and no background.

Regenerate: `python tools/brand_trace.py [name ...]` from the repo root (needs `numpy`). It splits each PNG into flat shapes
(one palette colour each) and ribbons (one shape per colour family, filled by a fitted `linearGradient`), outlines every shape
from the alpha channel and writes `svg/`. vtracer was tried first: colour mode bands the ribbons into dozens of layers and
binary mode wobbles on the 500 px sources, so the tool does its own contouring instead.

## Palette

Logo colours are used **as they are, in logos only**. They are not UI colours: most fail 4.5:1 as text or as a fill under white text.

| Logo colour | Hex | White on it | On white | On dark `#121316` |
|---|---|---|---|---|
| StudyFuel blue | `#004AAD` | 8.13 | 7.80 | 2.28 |
| StudyFuel green | `#7ED957` | 1.76 | 1.69 | 10.57 |
| PartnerFuel coral | `#FF5757` | 3.11 | 2.98 | 5.97 |
| PartnerFuel violet | `#8C52FF` | 4.41 | 4.23 | 4.22 |
| AdminFuel cyan | `#5CE1E6` | 1.57 | 1.51 | 11.83 |
| AdminFuel red | `#FF3131` | 3.66 | 3.51 | 5.07 |

UI colours derived from them (ratios are WCAG 2.x contrast):

| Where | Role | Hex | Contrast |
|---|---|---|---|
| StudyFuel app | accent / primary | `#004AAD` (light), `#9DB8FF` (dark) | unchanged, see `app/lib/core/tokens/sf_palette.dart` |
| PartnerFuel app, light | primary (white text on it) | `#8242FF` | 5.03; as text on the surface `#FAFAFC` 4.83 |
| PartnerFuel app, dark | primary (`#2A0A66` text on it) | `#B592FF` | 6.39; as text on the surface `#121316` 7.54 |
| PartnerFuel app | primary container (light / dark) | `#EDE4FF` on `#1E0052`; `#4A25A8` under `#EDE4FF` | 14.56 / 8.08 |
| AdminFuel panel | primary 600 (light buttons, links) | `#126F73` | 5.92 with white |
| AdminFuel panel | primary 500 (dark-mode buttons) | `#148185` | 4.66 with white |
| AdminFuel panel | primary 400 (links on dark) | `#38DAE0` | 7.94 on Filament's gray-800 `#2e2e2e` |

The PartnerFuel violet is darkened from `#8C52FF` (4.41:1, just under AA). The AdminFuel teal keeps the cyan's hue (182°) and
saturation and lowers the lightness until white text passes.

## Rules

- **Coral and red appear only in logos.** `#FF5757` and `#FF3131` are never a UI colour: red reads as error or destructive.
- **Status colours never change per role.** Paid, preparing, ready, collected, refunded (and cancelled, error) are the same in the
  student app, the partner app and the admin panel. `app/test/core/theme/partner_theme_test.dart` pins this; Filament's danger stays its own red.
- The partner accent is scoped: `PartnerThemeScope` wraps the app only while the signed-in role is `merchant`. Students never get it.
- Do not recolour, stretch or add a background to a logo. Put it on a surface that is light enough for the blue or dark enough for
  the green / cyan (the traced SVGs have no background of their own).
- Do not put the logo colours in `app/`'s widgets: only `sf_palette.dart` holds hex values.

## Not done yet

- **PartnerFuel wordmark in the partner shell header** needs an SVG renderer in the app, and `flutter_svg` is not in `app/pubspec.yaml`.
  A new package needs the PO's approval. The traced `svg/partnerfuel-wordmark-line.svg` is ready for it.
