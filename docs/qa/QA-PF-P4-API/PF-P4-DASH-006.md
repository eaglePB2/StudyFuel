---
issue_id: "PF-P4-DASH-006"
name: Timezone bucketing and zero fill
type: Verification
status: Closed
severity: -
module: "DASH"
---
### Buckets use paid_at (stored UTC) converted with AT TIME ZONE 'UTC' AT TIME ZONE <zone>; series is zero-filled.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest series and by_hour cases around 16:00 UTC midnight shifts; app.timezone confirmed UTC in config/app.php:68.
> - **Result:** 24 hourly points for today (future hours zero), exactly 7 or 30 daily points oldest first, by_hour has 24 entries; local day decides the bucket. Bucket keys match the generated starts.
> - **Conclusion:** Verified.
