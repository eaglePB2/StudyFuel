---
issue_id: "QA-SF-P1-03"
name: Health endpoint ok and 503
type: Verification
status: Closed
module: "CORE"
---
### GET /api/health returns 200 and 503 on DB failure.
> [!check]  Detailed Verification
> - **Test Case:** curl localhost:8000/api/health; HealthTest.php:3-26 (real closed-port connection).
> - **Result:** 200 {status:ok,db:ok}; failure case returns 503 {status:error,db:down} with no error detail leaked (HealthController.php:14-18).
> - **Conclusion:** Meets requirement 6.
