---
issue_id: "PF-P3-STOR-009"
name: Store image endpoints and media
type: Verification
status: Closed
severity: -
module: "STOR"
---
### Shop image endpoints give 800x800 JPEG at merchants/{uuid}.jpg, served only through the allowlisted /media dirs.
> [!check]  Detailed Verification
> - **Test Case:** StoreTest.php:226-274; routes web.php:21-24 allowlist foods|merchants; FoodImageRequest reused (field image, min 256); throttle store-image 20/min.
> - **Result:** Pass: 800x800 JPEG, old file deleted after the new one is saved, old kept on invalid upload, DELETE removes file and is a no-op without one, /media/merchants served, avatars and other dirs and missing files 404.
> - **Conclusion:** Contract Images section implemented.
