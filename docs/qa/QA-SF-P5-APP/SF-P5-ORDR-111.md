---
issue_id: "SF-P5-ORDR-111"
name: QR only for active orders, no token leak
type: Verification
status: Closed
module: "ORDR"
---
### The pickup QR appears only while the order is active and has a token; payload and logging checked.
> [!check]  Detailed Verification
> - **Test Case:** Read order_details_body.dart, order_pickup_panel.dart, sf_qr_panel.dart; grep for print, debugPrint and LogInterceptor.
> - **Result:** QR needs isActive and a token (order_details_body.dart:110), so collected orders never show it and lists never build one. Payload is studyfuel:pickup:{token} (order_pickup_panel.dart:18). Semantic label has the order code, not the token (line 27). No logging in lib. SfQrPanel uses qr_flutter on a white quiet zone, clamped to 320. Order code is tabular and selectable beneath. Ready banner text matches the spec.
> - **Conclusion:** QR rule and token handling are correct.
