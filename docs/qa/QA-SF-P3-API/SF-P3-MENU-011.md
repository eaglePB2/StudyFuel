---
issue_id: "SF-P3-MENU-011"
name: Migrations, seeder and demo data
type: Verification
status: Closed
module: "MENU"
---
### Migrations apply, roll back and re-apply cleanly, and the seeder is idempotent with only fictional data.
> [!check]  Detailed Verification
> - **Test Case:** migrate, migrate:rollback --step=4, migrate, db:seed twice on a scratch database in the isolated stack (dropped afterwards); tests/Feature/Browse/SeederTest.php; code read of the four migrations and database/seeders/BrowseDemoSeeder.php; git status of app/.
> - **Result:** Rollback drops the four tables in FK-safe order and re-migrate works. After two seed runs: 5 shops (1 inactive), 20 foods, 10 tags, 33 hours rows, 34 food_tag rows, no duplicates. FKs cascade, user_id unique, price/stock/count/weekday CHECKs enforced. Only "(demo)" names, example.test addresses, no images or ratings, no real stall names. Hours are rebuilt per run so the closed day follows the weekday. app/ is untouched (no changes in git status).
> - **Conclusion:** Meets docs/api/browse-v1.md:9-14,72-73. Judged: the open-all-day shop closes at 23:59:59 (exclusive), one second short of midnight; immaterial.
