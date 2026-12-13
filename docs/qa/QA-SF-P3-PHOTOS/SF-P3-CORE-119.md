---
issue_id: "SF-P3-CORE-119"
name: Hero photo stretched, not cropped
type: Bug
status: Closed
severity: High
module: "CORE"
---
### The food details hero photo is decoded at the slot's exact size, so a square upload is stretched about 2:1 instead of cropped.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Functional / visual distortion
> - **Observation:** `SfNetworkImage` wraps the source in `ResizeImage.resizeIfNeeded(w, h, source)` with both sides set (`app/lib/core/components/sf_network_image.dart:66-70`). The default policy is `ResizeImagePolicy.exact` (Flutter `image_provider.dart:1273`), so the bitmap is decoded at exactly w x h, aspect ratio ignored. `food_details_body.dart:86-91` uses a `double.infinity` x 180 slot (about 2:1 on a phone). The server stores 800x800 squares, so the decode squashes the square into 2:1 first. `BoxFit.cover` then sees a bitmap that already has the slot's aspect, crops nothing, and shows the whole picture stretched horizontally by about 2x. The 80x80 list cards are square, so they are not affected. The unit test enshrines the behaviour (`app/test/core/components/sf_network_image_test.dart`, "infinite width decodes at the laid-out width": 360 x 200 decode for any source).
> - **Evidence:** Reproduce with the test above, which shows a ResizeImage of 360x200 for a wide slot, or pump `FoodDetailsBody` with a square photo. The previous code (`Image.network`, `fit: cover`, no cache size) cropped correctly; this change is the regression. No screenshot: Flutter screen, no device run in this audit.
> - **Root Cause:** Passing both `cacheWidth` and `cacheHeight` (exact policy) for a slot whose aspect differs from the photo. The builder noted this for non-square photos and judged it harmless because uploads are square; that holds only for square slots, and the hero is not one.
> - **Impact:** Every food photo on the details page looks horizontally stretched. Visible on the screen the student uses to decide an order.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Use `ResizeImage(source, width: ..., height: ..., policy: ResizeImagePolicy.fit)` (or pass only the width for the hero), keep `BoxFit.cover`. Change the hero test to assert the photo is not distorted (decoded aspect equals the source aspect, or policy is fit).

> [!check] 2026-12-13 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit 22a94e4. `app/lib/core/components/sf_network_image.dart:74-84` now wraps the source in `ResizeImage(..., width: px, height: px, policy: ResizeImagePolicy.fit)` with px = max(slot width, slot height) x dpr (infinite width falls back to the slot height). The decode keeps the source aspect ratio, so a square upload decodes square and `BoxFit.cover` crops it; the decode is at least as large as the slot's longer side, so it stays sharp. Test `sf_network_image_test.dart:87-105` decodes a real 40x40 PNG in a 20x10 slot and asserts policy fit, decoded width == height and 20 px; against the old exact policy it fails on both the policy and the 20x10 decode. The infinite-width test (`:107-118`) was updated to match. flutter analyze: no issues; flutter test: 1597 passed, 0 failed.
> - **Sign-off:** 

