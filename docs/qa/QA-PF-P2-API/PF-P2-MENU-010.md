---
issue_id: "PF-P2-MENU-010"
name: Shared ImageService, avatar unchanged, image lifecycle
type: Verification
status: Closed
module: "MENU"
---
### Avatar keeps 512 out and 128 min; food gets 800 out and 256 min, EXIF upright, no metadata; old file deleted after the new one is saved; file removed on food delete; a refused upload keeps the old image.
> [!check]  Detailed Verification
> - **Test Case:** AvatarTest.php still passes (helpers moved to tests/Pest.php). MenuImageTest.php covers 255/256 px, png/webp, fake mime, 5 MB, pixel bomb, replace, delete, no-op delete, 20/min throttle apart from the write bucket. ImageService.php carries the same messages and code as the removed AvatarController/AvatarRequest code.
> - **Result:** All pass.
> - **Conclusion:** Matches contract; see PF-P2-MENU-003 for the stale path nit.
