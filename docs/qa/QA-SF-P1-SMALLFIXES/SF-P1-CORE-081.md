---
issue_id: "SF-P1-CORE-081"
name: Dev delete route guarded like advance
type: Verification
status: Closed
module: "CORE"
---
### `DELETE /dev/orders/{code}` exists only in local/testing, accepts only well-formed codes, and deletes one order.
> [!check]  Detailed Verification
> - **Test Case:** Read `routes/web.php:32-34`; `php artisan route:list --path=dev` with the normal env and with `APP_ENV=production` in `sffix-app-1`; Pest `DevAdvanceHttpTest` (forget test plus the existing advance tests).
> - **Result:** The route is inside the same `devCommandsEnabled` block as advance and has the same `where('code', 'SF-[2-9A-HJ-NP-Z]{6}')`. Non-dev env: no `dev` routes. Dev env: four dev routes including DELETE. Unauthenticated by design, like advance; unknown code returns 404 `not_found`; other orders are untouched (test). Cascades cover order lines, payments and ratings (migrations), no other table references orders.
> - **Conclusion:** Security of the route is acceptable for a dev-only stand-in. The rating cache issue is in 075.
