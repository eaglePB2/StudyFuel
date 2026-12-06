---
issue_id: "AF-P1-CORE-109"
name: Axe spec assertions are not vacuous
type: Verification
status: Closed
module: "CORE"
---
### The converted axe tests genuinely fail on serious/critical violations and only one rule is disabled.
> [!check]  Detailed Verification
> - **Test Case:** af-p1-accounts.spec.ts:121-143, 146-157, 392-448 (diff of fac0164).
> - **Result:** `axeScan` uses `expect.soft(blocking).toEqual([])` on serious/critical violations, so any hit fails the test; the old `test.fail()` tests 4b/4c are gone and their screens (admins light, admins/audit/students/partners dark) are folded into test 4. Only `label-content-name-mismatch` is disabled (FILAMENT_AXE_DISABLED, four list pages, comment gives the reason); the login and invite scans disable nothing. Moderate/minor violations are recorded in a11y-violations.json, not asserted (Wishlist by policy). Dark mode asserts the `dark` class so the scan is not silently light. Brand tokens unchanged: primary #004AAD at 600, success #7ED957 at 400 (AdminPanelProvider.php:44-52), #808080 appears only in a comment, and no longer as a gray shade. "Audit log" sentence case is applied in the resource (AdminAuditLogResource.php:35) and all spec locators match. Decision line present at docs/admin/af-p1-notes.md:28 (its figures 3.6, 3.9, 5.4, 5.3, 7.8 match my computation: 3.63, 3.95, 5.56 (notes say 5.4), 5.33, 7.81; minor rounding slip on #a1a1a1 on #2a2a2a).
