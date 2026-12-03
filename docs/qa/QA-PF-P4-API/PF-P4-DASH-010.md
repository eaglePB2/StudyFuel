---
issue_id: "PF-P4-DASH-010"
name: Validation and throttle
type: Verification
status: Closed
severity: -
module: "DASH"
---
### 422 on bad range; export throttled 10 per minute per user.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest rejects missing, unknown, empty and array range; export 11th request returns 429 while another stall still gets 200.
> - **Result:** Both pass; limiter keyed by user id (AppServiceProvider.php:57).
> - **Conclusion:** Verified.
