---
issue_id: "SF-P4-CHKO-015"
name: Access and throttle
type: Verification
status: Closed
module: "CHKO"
---
### Student-only access, 404 isolation and the 10/min throttle hold on all five endpoints.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/AccessTest.php (401; 403 forbidden for merchant and admin; 403 email_unverified; 403 account_deactivated; other student's order 404 on show/capture/cancel; non-numeric id 404); CreateOrderTest.php:158-169; routes/api.php:42-48; EnsureStudent.php.
> - **Result:** All as expected; the 11th create in a minute returns 429 throttled while another student is unaffected. An unverified non-student sees email_unverified before forbidden (middleware order, harmless).
> - **Conclusion:** Meets the Access section.
