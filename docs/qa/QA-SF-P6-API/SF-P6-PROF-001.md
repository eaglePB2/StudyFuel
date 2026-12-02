---
issue_id: "SF-P6-PROF-001"
name: EXIF orientation not applied
type: Wishlist
status: Open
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
