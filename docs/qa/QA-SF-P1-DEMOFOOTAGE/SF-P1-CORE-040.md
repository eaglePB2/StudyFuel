---
issue_id: "SF-P1-CORE-040"
name: Generated pictures are deterministic and fictional
type: Verification
status: Closed
module: "CORE"
---
### The stall and food pictures are drawn, repeatable and served by the media route.
> [!check]  Detailed Verification
> - **Test Case:** Read `DemoFootageSeeder.php picture()/hsl()` against `MediaController.php`, `routes/web.php:22-24` and `DemoFootageTest.php:172-181`. Not run (no PHP, docker or DB allowed).
> - **Result:** Each JPEG is drawn with GD (gradient, plate, 9 blobs) from a `Mt19937` seeded with `crc32(name)`, so the same name gives the same file on every run. The name is `md5(name)` cut into 8-4-4-4-12 hex plus `.jpg`, matching the route's `{dir}` allowlist (`foods|merchants`) and file pattern. Stalls use the name, foods use stall name plus food name (no clash). `hsl()` math is the standard formula; values stay in range (lightness 88 down to 69). No photo, no external fetch, GD is installed in `backend/Dockerfile:8`. The test asserts every stall and food has a path of that shape and that the file exists. App side: `SfNetworkImage` takes `image_url` (`url('/media/..')`, built from the request host, so it works at 10.0.2.2:8106).
> - **Conclusion:** Verified statically. Side effect on shared storage is SF-P1-CORE-038.
