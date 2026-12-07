---
issue_id: "AF-P2-CORE-105"
name: Policies, partner fields, folded-in items, demo hook
type: Verification
status: Closed
module: "CORE"
---
### Policies, partner resource fields, AUDT-003, STUD-006 and the demo hook behave as specified.
> [!check]  Detailed Verification
> - **Test Case:** Read CataloguePolicy, FaqPolicy, AppServiceProvider.php:50-55 and 92-94, PartnerFood/Store/Review resources, PartnerFoodController counts, AdminAuditLogResource.php:45-48, Csv.php; CatalogueAccessTest, PartnerViewTest, DemoAdminHideTest, CsvExportTest.
> - **Result:** Shops/foods/reviews/tags can never be created, edited or deleted through policies; only panel-access admins reach the screens. admin_hidden and hidden fields and on/off counts match the docs, which were updated. Audit table eager loads admin, subject and shop owner (test counts queries). Csv phone rule leaves '+60 12-345' alone and still prefixes '+1+1' and '+SUM(1)'. DemoAdminHide is registered only in local and testing. Docs in af-p2-notes.md and docs/api match behaviour.
> - **Conclusion:** Met. No shortcut: comments in this diff, so no ponytail-debt items.
