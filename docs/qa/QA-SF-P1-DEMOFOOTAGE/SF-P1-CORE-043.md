---
issue_id: "SF-P1-CORE-043"
name: footage.md states, ports and time window match the code
type: Verification
status: Closed
module: "CORE"
---
### Compared the doc with `DemoFootage.php`, `record.mjs`, `docker-compose.yml`, the seeder and `PickupSlots.php`.
> [!check]  Detailed Verification
> - **Test Case:** Read each claim against the code.
> - **Result:** States match (`DemoFootage.php:23-25`: clean states s01-s04, s08, s12-s15, s17; order states s05, s06, s07, s09, s10, s11, s16). Ports 8106 / 5446 / 8129, project rec1, emulator-5554, Pixel_10 size 1080x2400 and demo clock 10:30 match `record.mjs:17-18,71-81,134` and the compose variable names. Stalls: hours 00:00 to 23:59:59 for weekdays 1-7 (`DemoFootageSeeder.php:209`). Slots follow the server clock in `Asia/Kuala_Lumpur` (`config/studyfuel.php:19`); the grid never crosses midnight (`PickupSlots.php:46`); `closing_soon` is under 30 minutes left, i.e. from 23:29:59 (`CheckoutQuoter.php:87`). `footage-out/` is gitignored (`.gitignore:27`) and the no-overwrite rule is real (`record.mjs:51`). Small drifts: SF-P1-CORE-047.
> - **Conclusion:** Verified; only cosmetic drift.
