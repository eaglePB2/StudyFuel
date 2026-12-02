---
issue_id: "SF-P6-PROF-006"
name: Avatar upload and delete verified
type: Verification
status: Closed
module: "PROF"
---
### Upload re-encodes to a 512x512 JPEG without EXIF, deletes the old file, and refuses bad input safely.
> [!check]  Detailed Verification
> - **Test Case:** AvatarController.php:15-40, AvatarRequest.php, AvatarTest.php: fake EXIF/GPS bytes absent from output; exactly one file on disk (original not stored); centre crop of wide and tall input checked by pixel colours; png and webp accepted; real mime checked, not extension; missing file; 5 MB boundary; 127 px refused and 128 px accepted; 20000x20000 header refused before decoding; undecodable PNG gives 422 not 500 and stores nothing; new UUID name each time and old file deleted after save; old photo kept when the new one is refused; DELETE removes the file and is a no-op without a photo; 10/min throttle; unverified OK; 401/403. Dockerfile adds `gd`; webp works in the container. Transparent areas become white (AvatarController.php:63).
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
