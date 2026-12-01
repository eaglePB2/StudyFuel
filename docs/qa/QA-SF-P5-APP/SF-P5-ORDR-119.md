---
issue_id: "SF-P5-ORDR-119"
name: advanceOrder has no timeout
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### advanceOrder can hang the integration test forever and puts the order code in the URL unencoded.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test robustness
> - **Observation:** advance_order.dart:24-33 has no timeout on postUrl, close or the body read. `$code` goes into the path as-is. backendOrigin (lines 9-15) drops any path other than the trailing /api, which is fine for the default 10.0.2.2:8000. HttpClient is closed in finally (line 35); no secrets are present. advance_order_test.dart covers the origin cases.
> - **Root Cause:** Default HttpClient has no overall timeout.
> - **Impact:** If the backend stalls, the test hangs until the runner timeout instead of failing with a clear message. Codes are `SF-XXXXXX`, so the encoding is harmless today.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add `.timeout(const Duration(seconds: 10))` around the request and use `Uri.encodeComponent(code)`.
