---
issue_id: "QA-SF-P4-08"
name: Production seed creates nothing
type: Verification
status: Closed
module: "CORE"
---
### db:seed and migrate --seed in production create no accounts or shops.
> [!check]  Detailed Verification
> - **Test Case:** Read DatabaseSeeder.php:15-45; grep of ->call( and Seeder::class in database/app/routes; ran SeederTest production case.
> - **Result:** Pass. run() returns first unless env is local or testing (:18-20); the only ->call() is BrowseDemoSeeder from inside that guarded run(); DashboardDemoSeeder and PartnerSalesDemoSeeder are not called by it (run by name only); no migration or console command creates users. migrate --seed runs DatabaseSeeder so it is covered. Test asserts 0 users, merchants, foods.
> - **Conclusion:** Fixed. Note: staging or any non-local APP_ENV also gets nothing, as documented in README.md:40.
