---
issue_id: "PF-P1-ORDR-110"
name: Polling is lifecycle and tab aware
type: Verification
status: Closed
module: "ORDR"
---
### The 15 s poll runs only while the Orders tab is visible and the app is resumed.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_orders_screen.dart:39-61 and PollingTimer (orders_polling.dart:156-196); confirmed in go_router 18.1.4 route.dart:1777-1779 that each shell branch is wrapped in Offstage plus TickerMode(enabled: isActive); tests at merchant_orders_screen_test.dart:309-319 (background) and :321-331 (History segment still polls). No test selects another tab, so that part was verified from source only.
> - **Result:** A hidden tab or a pushed scanner turns TickerMode off and the timer stops; returning polls at once (:51-58); background pauses through the lifecycle observer. Interval is 15 s as in the contract.
> - **Conclusion:** Correct.
