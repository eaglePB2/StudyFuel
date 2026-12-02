---
issue_id: "SF-P6-PROF-001"
name: EXIF orientation not applied
type: Wishlist
status: Closed
severity: Medium
module: "PROF"
---
### Portrait phone photos may be stored sideways because the EXIF rotation is ignored.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Known deviation (`shortcut:` comment, debt)
> - **Observation:** backend/app/Http/Controllers/Profile/AvatarController.php:54-72 `squareJpeg()` decodes with `imagecreatefromstring` and crops without reading the EXIF Orientation tag. The contract says re-encoding drops EXIF, so the rotation is lost. No test covers it.
> - **Root Cause:** Orientation is metadata and GD ignores it; the builder marked it a shortcut.
> - **Impact:** Medium: a camera JPEG with Orientation 6 or 8 shows rotated. Mitigated if the app's `image_picker` (with maxWidth/maxHeight set) bakes the rotation in, which is not guaranteed on every device.
> - **Action Items:**
>   - [ ] `Backend`: Read `exif_read_data` orientation (needs ext-exif) and `imagerotate` before cropping, with one test; or confirm in app QA that picker output is upright and note it in profile-v1.md.
>   - [ ] `Frontend`: Verify on a real device that a portrait photo uploads upright.


> [!check] 2026-12-02 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** AvatarController.php:76-100 `upright()` reads Orientation with `exif_read_data` on a memory stream and applies it before the square crop (AvatarController.php:62). Table re-derived independently against the EXIF spec (imagerotate is counter-clockwise): 2 flip H; 3 rotate 180; 4 flip V; 5 transpose = flip H + 90 CCW; 6 = 270 CCW (90 CW); 7 transverse = flip H + 270 CCW; 8 = 90 CCW. Each gives the right quadrant layout for [R G; B Y]. Match is strict, so 0, 9, 65535, strings, arrays, missing tag, PNG and unreadable EXIF fall to default (no change, no 500; checked with truncated/garbage APP1 and non-JPEG bytes). Only Orientation is read; nothing from the tags is stored or echoed; output is still a re-encoded 512x512 JPEG without metadata. Dockerfile:8 adds `exif`; extension confirmed loaded in the running container. AvatarTest.php:123-152: seven orientations with distinct expected quadrant colours (a swapped pair fails), plus 1, no tag, 0, 9, 65535 and PNG unchanged; the fixture asserts it really carries the tag. profile-v1.md unchanged. See SF-P6-PROF-009 for a small follow-up.
> - **Sign-off:** 
