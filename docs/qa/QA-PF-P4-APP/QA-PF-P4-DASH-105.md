---
issue_id: "QA-PF-P4-DASH-105"
name: Chart, busiest hours, top foods, reviews match spec
type: Verification
status: Closed
module: "DASH"
---
### salesChart, BusiestHours, TopFoodsCard, SalesRatingCard, RecentReviewsSection read against the spec; sales_data_test and merchant_sales_screen_test for each range.
> [!check]  Detailed Verification
> - **Test Case:** Today labels every 3h (24 bars), 7d weekday names, 30d every 5th day; tooltip carries revenue and orders; SfBarChart has a Semantics summary with total and best hour/day; busiest hours hidden for Today and shown as Busiest 12:00-13:00 otherwise; Removed from menu text for deleted foods; rating card has average, count, comparison and all-time; 3 recent reviews plus See all reviews; empty state is a calm message. Timestamps use wallClock (sales_dashboard.dart:50-55), so +08:00 hour and day are read as written, not converted to UTC. Null-safety: average_order_sen, rating averages and comment are optional and tested.
> - **Result:** Conforms.
> - **Conclusion:** 
