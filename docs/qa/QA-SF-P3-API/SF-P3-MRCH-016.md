---
issue_id: "SF-P3-MRCH-016"
name: Query-count tests deterministic
type: Verification
status: Closed
module: "MRCH"
---
### The two query-count tests no longer depend on wall-clock timing, and no other test depends on the real clock.
> [!check]  Detailed Verification
> - **Test Case:** Reviewed the fix (MerchantsTest.php:119-143, FoodsTest.php:268-294); ran the full suite 4 times serially; probed query counts; grepped every clock use in backend/tests.
> - **Result:** 207 passed in 4 of 4 serial runs. Pint passes (93 files). Two earlier failed runs were my own overlapping runs sharing one test database, not a product or test defect. Open-now, seeder lunch-break and "closed today" tests pin the clock with travelTo in Asia/Kuala_Lumpur (MerchantsTest.php:23,49,76,81; SeederTest.php:62,72,80,87-89; MerchantDetailTest.php:7; FoodDetailTest.php:7) and the unit tests use fixed instants (OpeningHoursTest.php:73-93, including a UTC vs KL midnight case), so they cannot fail near midnight. SeederTest.php:62 seeds at the real date but only asserts shops whose hours do not depend on the seed weekday. Assertions are not weakened: strict equality of few and many kept.
> - **Conclusion:** SF-P3-MRCH-013 is fixed; no other nondeterministic test found.
