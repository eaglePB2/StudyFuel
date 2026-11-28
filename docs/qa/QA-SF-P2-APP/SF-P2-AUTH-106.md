---
issue_id: "SF-P2-AUTH-106"
name: Contract endpoints and bodies match
type: Verification
status: Closed
module: "AUTH"
---
### All 8 endpoints, request bodies and error mapping match the contract.
> [!check]  Detailed Verification
> - **Test Case:** Read AuthRepository against docs/api/auth-v1.md for all 8 endpoints, bodies, device_name, phone normalised to +601, and 422/401/403/429 mapping (retry_after from body or header).
> - **Result:** All 8 paths under /v1/auth and request bodies match; register never sends role; error codes map to app copy in auth_messages.dart; 429 retry_after parsed (api_client.dart:130-136). auth_repository_test and api_client_test assert these.
> - **Conclusion:** Matches the contract. Reset handling follows the coordinator-updated contract (invalid_code only), not flagged.
