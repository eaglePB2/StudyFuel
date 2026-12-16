---
issue_id: "SF-P1-CORE-054"
name: All 12 brand SVGs are valid vector files
type: Verification
status: Closed
module: "CORE"
---
### Every file in `brand/svg` and the two in `backend/public/brand` is a clean vector.
> [!check]  Detailed Verification
> - **Test Case:** Script over all 14 SVGs: `<image`, `data:image`, `base64` counts; `<title>` and `role="img"`; `viewBox` present and no width/height; any `<rect`; gradient `id`s unique and each referenced by `url(#id)`, and no reference without a definition. Checked the viewBoxes against `compare.png`. Sizes 5.8-27 KB.
> - **Result:** 0 raster or embedded images. Every file has a title, role and tight viewBox (for example 248x208 for the AF mark, 366x69 for the AF line). No `<rect>`, so no fixed background. Gradient ids are unique per file and all referenced (ids repeat across files, but the files are used as `<img>`/favicon only, so no clash). The two backend copies are byte-identical to `adminfuel-wordmark-line.svg` and `adminfuel-mark-icon.svg`. `ponytail-review` pass of `tools/brand_trace.py` found no defect (one-off tool, per-pixel Python loops are slow but run rarely).
> - **Conclusion:** Verified.
