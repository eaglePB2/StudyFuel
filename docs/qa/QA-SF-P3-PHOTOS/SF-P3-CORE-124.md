---
issue_id: "SF-P3-CORE-124"
name: Photos keep their aspect ratio
type: Verification
status: Closed
module: "CORE"
---
### A square photo in a wide slot decodes square, is cropped by cover and stays sharp.
> [!check]  Detailed Verification
> - **Test Case:** `sf_network_image_test.dart:87-105` builds a real 40x40 PNG in a 20x10 slot, resolves the `ResizeImage` and checks the decoded bitmap; `:107-118` checks the infinite-width case at DPR 2. Reasoned against the old code (`ResizeImage.resizeIfNeeded(w, h, source)`, policy exact): the decode would be 20x10, so `width == height` and `policy == fit` both fail.
> - **Result:** Pass. Decoded 20x20 (larger slot side), policy fit. In the 360x180 hero this decodes a 360 px square at scale 1, so cover crops the top and bottom with no stretch and no upscaling. `flutter analyze`: no issues. `flutter test`: 1597 passed, 0 failed (run by QA).
> - **Conclusion:** SF-P3-CORE-119 is fixed; the 80x80 list cards are unchanged (square slot, same decode).
