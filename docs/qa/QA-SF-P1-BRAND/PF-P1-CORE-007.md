---
issue_id: "PF-P1-CORE-007"
name: Launcher icons unchanged, splash alpha identical
type: Verification
status: Closed
module: "CORE"
---
### Launcher icon assets and Android resources are untouched, and the re-rendered splash mark matches the old one.
> [!check]  Detailed Verification
> - **Test Case:** `git diff d9485ad~1 d9485ad -- app/android app/ios app/assets/branding`: only `README.md` and `splash-mark.png` change; `icon-*.png` and native resources are unchanged. Decoded both splash PNGs (960x960 RGBA) and compared alpha: bounding box (262,285)-(698,673) identical in both; mean alpha difference 0.0313 (max 74 on anti-aliased edges).
> - **Result:** Matches the author figure (0.03, same bbox). Design unchanged; the file is 963 bytes smaller from re-encoding.
> - **Conclusion:** Verified. Colour channels not compared (alpha only).
