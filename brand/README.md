# Brand assets

Three brands, one app. Students use **StudyFuel**, merchants use **PartnerFuel** (the role is picked by the account after login),
admins use **AdminFuel** (the Filament panel at `/admin`). The launcher icon and store identity stay StudyFuel.

## Files

| File | What |
|---|---|
| `source-png/<brand>-{mark,wordmark}-{transparent,white,profile}.png` | The originals from the PO. `-transparent` is the tracing source; `-white` has a white background and traces badly. |
| `svg/<brand>-mark.svg` | Mark (`SF` / `PF` / `AF`): letters and ribbon only, no text under it. All three share one canvas (one `viewBox`), so they are the same size and their letters sit in the same place. |
| `svg/<brand>-wordmark.svg` | Wordmark with its small second line (`-STUDYFUEL-`). Not used by any app or panel. |
| `svg/<brand>-wordmark-line.svg` | One-line wordmark, the logo for headers (the app bar, the AdminFuel topbar). The letters are set in the Gearzero font, converted to outlines (see Lettering and font licence). Both ribbons are the brand's own mark's ribbon: the right one as in the mark, the left one its horizontal mirror, scaled to the ribbon height of the line (the mark's fills and gradients are kept). The three marks do not share one ribbon shape: each has its own trace. |
| `svg/<name>-on-dark.svg` | Dark-surface copy of the in-app logos (`studyfuel-mark`, `studyfuel-wordmark-line`, `partnerfuel-mark`, `partnerfuel-wordmark-line`), also in `app/assets/brand/`. `SfBrandLogo` picks it from the theme brightness. PartnerFuel needs no change on dark, so its copy is identical. |
| `svg/adminfuel-wordmark-line-on-light.svg` | The AdminFuel line logo with the cyan darkened for the white Filament topbar; also in `backend/public/brand/`. `adminfuel-wordmark-line.svg` is the dark-mode logo (`brandLogo` / `darkModeBrandLogo`). |
| `svg/compare.png` | Every logo on a white and on a dark surface, each with its surface variant where one exists (regenerated for the variants; the source-PNG column was dropped). Made from `tools/brand_compare.html`: serve the repo root (`python -m http.server`), open it at 1200 px wide, full-page screenshot. |
| `studyfuel-mark.svg`, `studyfuel-mark-icon.svg` | The earlier hand-drawn StudyFuel mark (no label, 2.4 KB). **Kept**: it is smoother than a trace, and `studyfuel-mark-icon.svg` is the source of the launcher-icon PNGs (`app/assets/branding/README.md`); `backend/public/brand/studyfuel-mark.svg` is a copy. The app now shows the traced `svg/studyfuel-mark.svg` (same canvas as PF and AF); the launcher icon and splash still come from the hand-drawn file. |
| `studyfuel-mark-compare.png` | Comparison sheet of the hand-drawn mark. |

Sizes (bytes): see `ls -l brand/svg`. Marks are 6-7 KB, two-line wordmarks 20-27 KB, one-line wordmarks 11-15 KB; all are plain paths plus
`linearGradient`s, with no raster and no background.

Regenerate, from the repo root, in this order: `python tools/brand_trace.py [name ...]` (needs `numpy`), then
`python tools/brand_finish.py <path to gearzero.otf>` (needs `fonttools`; one canvas for the marks, Gearzero lettering, each wordmark line's ribbons taken from its own mark, copies to `app/assets/brand/` and `backend/public/brand/`), then `python tools/brand_variants.py` (surface variants, below). `brand_trace.py` splits each PNG into flat shapes
(one palette colour each) and ribbons (one shape per colour family, filled by a fitted `linearGradient`), outlines every shape
from the alpha channel and writes `svg/`. It drops the small label row of the sources (marks) and the second line (wordmark lines). vtracer was tried first: colour mode bands the ribbons into dozens of layers and
binary mode wobbles on the 500 px sources, so the tool does its own contouring instead.

## Lettering and font licence

The three one-line wordmarks (STUDYFUEL, PARTNERFUEL, ADMINFUEL) are set in **Gearzero** by `tools/brand_lettering.py`, called from
`brand_finish.py`: the font's own advances and GPOS `kern` pairs, converted to plain paths (no `<text>`, no font name in the SVGs),
one path per colour (STUDY / FUEL, PARTNER / FUEL, ADMIN / FUEL keep the traced colours). Height, baseline and centre are the traced
letters'; the lettering is set first (the traced ribbons move apart or together to flank it), then both ribbons are replaced by the brand's mark ribbon, centred where the old ones were, so the gap to the letters stays as it was. Re-running `brand_finish.py` on finished files changes nothing; it does not need a re-trace (a re-trace is not byte-reproducible). The marks (SF / PF / AF) and the two-line wordmarks are still the traced originals. Gearzero's A has no crossbar, so ADMINFUEL reads
"ΛDMIN"; that is the typeface, not a bug.

- Font: Gearzero, designer Hizkia Typia Nesia, from Fontria. Its README: "License: Free - Personal use (commercial license at source)".
- **PO decision 2026-12-22:** this project's use counts as personal use: a university final-year project, at most shown on a résumé or portfolio.
- **A commercial licence from the source is needed if the wordmarks are ever sold or run for real stalls.** Until then, no further licence step.
- The `.otf` is **not in the repo and must never be committed**; keep it outside the checkout and pass its path to `brand_finish.py`
  (or set `GEARZERO_OTF`). The generated SVGs contain outlines only.

## Surface variants

`python tools/brand_variants.py` (standard library only) copies a logo and moves every colour that is under 3.2:1 on its surface
along its own lightness (hue and saturation kept). It prints the report below. Pale or grey gradient stops (the ribbons' glints)
keep their colour. Letterforms (flat fills) against the surface:

| Logo | Surface | Colour | Before | After |
|---|---|---|---|---|
| AdminFuel line logo | white `#FFFFFF` (Filament light topbar) | cyan `#5CE1E6` -> `#199FA4` | 1.57 | 3.21 |
| AdminFuel line logo | white | red `#FF3131` | 3.66 | unchanged |
| AdminFuel line logo | Filament dark `#1F1F1F` | cyan, red | 10.49 / 4.50 | unchanged (no variant) |
| StudyFuel mark and wordmark | app dark `#121316` | blue `#004AAD` -> `#005EDB` | 2.28 | 3.21 |
| StudyFuel | app dark | green `#7ED957` | 10.57 | unchanged |
| PartnerFuel | app dark | coral `#FF5757`, violet `#8C52FF` | 5.97, 4.22 | unchanged |

**Kept as they are (PO decision 2026-12-22):** on the app's light surface the StudyFuel green `#7ED957` is 1.69:1 and the PartnerFuel coral
`#FF5757` is 3.11:1 on white (2.98 on `#FAFAFC`). Logotypes are exempt from WCAG 1.4.3 / 1.4.11, so no light variant is made
(closes SF-P1-CORE-058 and PF-P1-CORE-013). If one is ever wanted, it is one more line in `JOBS`.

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
| PartnerFuel app | secondary container: tonal button (Scan), selected segment, selected chip (light / dark) | `#E4DAF9` and `#3F3558`; text `#1B1030` and `#E9DEFF` | 13.49 / 8.79 |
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
