---
issue_id: "SF-P3-MRCH-007"
name: Merchant list and detail match contract
type: Verification
status: Closed
module: "MRCH"
---
### Merchant list and detail return the contract field names, ordering, 404 and visibility, with correct opening-hours logic.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Browse/MerchantsTest.php, MerchantDetailTest.php, tests/Unit/OpeningHoursTest.php (all pass); code read of backend/app/Support/OpeningHours.php and MerchantBrowse.php; probes of id forms.
> - **Result:** assertExactJson shapes match MerchantSummary and Merchant; hours only for open days, ordered by weekday, as HH:MM; tags distinct, sorted, from active foods only; inactive shops absent from the list and 404 on detail; order is open-now first, then lower(name), then id. is_open_now boundaries (open inclusive, close exclusive, break start inclusive, break end exclusive, half-set break ignored, no row = closed) and Asia/Kuala_Lumpur conversion with weekday rollover are tested to the second. Zero-padded ids and extra query strings resolve; non-numeric, negative, decimal and 23-digit ids give 404 not_found.
> - **Conclusion:** Meets docs/api/browse-v1.md:19,25-34,47-51. The id regex (backend/routes/api.php:33,35) is an acceptable equivalent of whereNumber and keeps out-of-range ids away from bigint.
