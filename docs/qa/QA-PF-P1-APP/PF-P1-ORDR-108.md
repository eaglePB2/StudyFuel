---
issue_id: "PF-P1-ORDR-108"
name: Endpoints and bodies match contract
type: Verification
status: Closed
module: "ORDR"
---
### Repository calls match docs/api/partner-orders-v1.md.
> [!check]  Detailed Verification
> - **Test Case:** Read partner_orders_repository.dart and partner_order.dart against the contract; ran partner_data_test.dart.
> - **Result:** GET /v1/partner/orders?scope=active|history&page=N (repo:55-64; OrdersScope names are active and history); POST orders/{id}/advance body {status} (:67-73); POST handover sends exactly one of pickup_token or code (:77-84, assert :78); code is sent without SF- (pickup_code.dart:16-20); payload prefix studyfuel:pickup: enforced (pickup_code.dart:1-10); 404 not_found gives HandoverNotFound (:87); 422 already_collected with order gives AlreadyCollected (:88-91); invalid_transition surfaces as ApiValidationException. PartnerOrder has no pickup token field.
> - **Conclusion:** Conforms.
