---
issue_id: "PF-P3-STOR-013"
name: Existing test edits legitimate
type: Verification
status: Closed
severity: -
module: "STOR"
---
### The edits to existing tests are justified by the contract.
> [!check]  Detailed Verification
> - **Test Case:** git diff HEAD on tests: MenuImageTest.php removed the 'merchants dir' 404 case and its seeded file; QuoteTest, FoodDetailTest, MerchantDetailTest, MerchantsTest only add is_paused false and paused_until null to expected shapes.
> - **Result:** Pass. The removed case asserted /media/merchants/{file} is 404 for an existing file, which is now wrong because the contract adds merchants to the allowlist. Equivalent coverage exists in StoreTest.php:265-273 (served when present, 404 when missing; avatars and other dirs still 404). The remaining dir cases in MenuImageTest are untouched.
> - **Conclusion:** Edits are legitimate, no coverage lost.
