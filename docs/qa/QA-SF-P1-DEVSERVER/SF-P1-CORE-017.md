---
issue_id: "SF-P1-CORE-017"
name: Pest suite passes on FrankenPHP
type: Verification
status: Closed
module: "CORE"
---
### The backend test suite still passes unchanged on the new server image.
> [!check]  Detailed Verification
> - **Test Case:** docker compose exec -T app php artisan test
> - **Result:** 207 passed (726 assertions), 112.67 s.
> - **Conclusion:** No backend regression from the image swap; pdo_pgsql and pcntl load via install-php-extensions.
