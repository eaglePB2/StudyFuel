---
issue_id: "SF-P5-ORDR-110"
name: Polling lifecycle
type: Verification
status: Closed
module: "ORDR"
---
### Timers stop when the tab or page is hidden, the app is paused, or the order is collected, and are always disposed.
> [!check]  Detailed Verification
> - **Test Case:** Read PollingTimer (orders_polling.dart), OrdersScreen and OrderDetailsBody.
> - **Result:** Enabled only when TickerMode is on and the app is resumed; resume ticks once at once; dispose cancels the timer and removes the observer (orders_screen.dart:53-57, order_details_body.dart:52-56); details polling stops when isActive turns false (line 50); the list polls only in Active. polling_timer_test.dart and the screen tests pass.
> - **Conclusion:** No leaked timer or observer found. Intervals 30 s and 15 s match the contract.
