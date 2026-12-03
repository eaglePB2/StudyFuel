---
issue_id: "PF-P3-STOR-006"
name: Access and own-shop scope
type: Verification
status: Closed
severity: -
module: "STOR"
---
### Access is merchant-only and always acts on the caller's own shop.
> [!check]  Detailed Verification
> - **Test Case:** StoreTest.php:38-49, 63-86 for all 7 endpoints: no token, student, admin, merchant without a shop. Routes api.php:64 use auth:sanctum, active, verified, merchant; controller uses $request->user()->merchant everywhere; no {id} in any path.
> - **Result:** 401 without token; 403 code forbidden for student, admin and shopless merchant; GET returns only the caller's shop; inactive shop shows is_active false and is read-only.
> - **Conclusion:** Contract Access section implemented.
