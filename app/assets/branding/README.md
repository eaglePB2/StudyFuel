# Branding sources

PNG sources for `flutter_launcher_icons` and `flutter_native_splash` (config at the bottom of `pubspec.yaml`). Neither tool reads SVG, so the PNGs are rasterised from `brand/studyfuel-mark-icon.svg` (108x108 safe-zone variant, mark spans ~66% of the canvas).

| File | Size | Use |
|---|---|---|
| `icon-foreground.png` | 1024, transparent | Android adaptive foreground (mark inside the central 66%) |
| `icon-monochrome.png` | 1024, transparent | Android 13 themed icon (single-colour silhouette, alpha only) |
| `icon-full.png` | 1024, white bg | iOS icon and legacy Android icon (`image_path`; mark enlarged to ~80%) |
| `splash-mark.png` | 960, transparent | Splash image; mark fits the inner 2/3 (640px) for the Android 12 circle mask |

Adaptive background is solid white `#FFFFFF`: the mark is blue + green with a grey fade, so it needs a light neutral backdrop to keep contrast. Dark splash uses `#121316` (`SfPalette.darkSurface`).

## Regenerate

1. Rasterise the SVG (`splash-mark.png` was re-rendered with headless Edge: `msedge --headless=new --default-background-color=00000000 --window-size=960,960 --screenshot=... page.html`, an `<img>` of `brand/studyfuel-mark-icon.svg` at 960x960; same pixels as before. Otherwise Chromium via playwright-core, headless; one page per size, `omitBackground` for the transparent ones; the monochrome one is the same SVG with defs removed and every fill set to `#000`; `icon-full` uses viewBox `9 9 90 90` on a white background).
2. From `app/`:
   ```
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```

These PNGs are the only raster logos. Android draws the launcher icon and splash before Flutter starts, so they cannot be SVG; every in-app logo is an SVG shown by `SfBrandLogo` (`assets/brand/`).
