---
issue_id: "AF-P1-CORE-111"
name: Placeholder fix causes no regression
type: Verification
status: Closed
module: "CORE"
---
### The Admins list change is display-only: sorting, CSV export and the Admin suite are unaffected.
> [!check]  Detailed Verification
> - **Test Case:** `docker compose -p af1 exec app php -d memory_limit=1G vendor/bin/pest tests/Feature/Admin`; code review of AdminResource.php:53-75.
> - **Result:** 116 passed (560 assertions). Neither changed column was sortable before or after (only `created_at`, :64), so sorting is unchanged. The CSV export closure (:69-75) builds its own values ('yes'/'no' for Super admin) and has no Last active column, so it does not read the table state. The date text uses the same timezone (`studyfuel.timezone`, set in AdminPanelProvider.php:25) and format (`M j, Y H:i:s`) as Filament's `dateTime()` default, so it matches the Created column. Existing tests assertTableColumnHidden/Visible('last_active_at') (AdminTest.php:53,56) still pass. Gap: no test asserts the new "Never"/"No" text (the Playwright check covers "Never" only).
