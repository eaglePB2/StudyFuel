---
issue_id: "PF-P1-ORDR-116"
name: Integration test matches contract
type: Verification
status: Closed
module: "ORDR"
---
### partner_orders_flow_test.dart and support/demo_order.dart agree with the contract and support/advance_order.dart (read only; not run, backend not merged).
> [!check]  Detailed Verification
> - **Test Case:** Read both files against docs/api/partner-orders-v1.md (dev route) and advance_order.dart.
> - **Result:** POST /dev/partner/demo-order with merchant_email expects 201 and data id, code, pickup_token (demo_order.dart:36-53), using the same backendOrigin and HttpClient style as advance_order.dart. Flow: login as the seeded merchant (password matches backend/README.md:45), wait for the card by poll (40 s covers two polls), Start preparing, Mark ready, typed code through the real sheet, History shows '#CODE' (matches SfOrderCard), token path through the shared function, repeat gives AlreadyCollected. The offstage Hand over card button is not matched by the sheet finder. No defect found; the camera view is faked by design.
> - **Conclusion:** Looks correct; unproven until the backend merges.
