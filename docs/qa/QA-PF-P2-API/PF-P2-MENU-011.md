---
issue_id: "PF-P2-MENU-011"
name: /media route and image_url from request host
type: Verification
status: Closed
module: "MENU"
---
### Only foods/<lowercase uuid>.jpg is served, with immutable cache headers; image_url is built from the request host.
> [!check]  Detailed Verification
> - **Test Case:** MenuImageTest.php 'GET /media': 17 traversal, wrong-dir and bad-name cases all 404; served bytes match; Cache-Control public, max-age=31536000, immutable; route sits under withoutMiddleware('web') (routes/web.php:14-24). MerchantBrowse::imageUrl uses url('/media/'.$path) (MerchantBrowse.php:53); FoodsTest and MerchantsTest use host 10.0.2.2.
> - **Result:** All pass.
> - **Conclusion:** Matches contract.
