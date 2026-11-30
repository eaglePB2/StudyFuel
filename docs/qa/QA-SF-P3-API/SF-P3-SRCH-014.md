---
issue_id: "SF-P3-SRCH-014"
name: Malformed UTF-8 rejected with 422
type: Verification
status: Closed
module: "SRCH"
---
### Invalid UTF-8 and odd parameter shapes on GET /foods now give 422 or 200, never 500, and valid multibyte text still works.
> [!check]  Detailed Verification
> - **Test Case:** Live probes against the isolated stack: q=%FF, %C0%AF, %E2%82; tags[]=%FF, %E2%82; q[]=x; tags=abc; tags[][]=x; tags[%FF]=x; q=%00, q=a%00b, tags[]=a%00; sort=%FF; merchant_id=%FF; q of 40 euro signs; q=euro+emoji; tags[]=euro.
> - **Result:** Malformed UTF-8 in q/tags => 422 ("must be valid UTF-8 text"); array/string misuse and bad sort/merchant_id => 422; NUL bytes, a malformed array key, valid multibyte and a 120-byte (40 char) q => 200. No 500 anywhere. Pest 207 passed x4 runs; Pint passes (93 files).
> - **Conclusion:** SF-P3-SRCH-001 is fixed (FoodIndexRequest.php:14-24, FoodsTest.php:294-304).
