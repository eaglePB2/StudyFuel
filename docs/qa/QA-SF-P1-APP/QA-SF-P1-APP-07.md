---
issue_id: "QA-SF-P1-APP-07"
name: API client and dependency sanity
type: Verification
status: Closed
module: "CORE"
---
### SF-P1-CORE-007: The API client, token store and dependencies match the brief, with no Firebase and no payment secrets.
> [!check]  Detailed Verification
> - **Test Case:** Read `api_client.dart`, `token_store.dart` and `pubspec.yaml`, and grepped for firebase, paypal and dynamic_color.
> - **Result:** API_BASE_URL defaults to http://10.0.2.2:8000/api, the bearer interceptor attaches a token only when one is stored, typed errors cover 401, 403, 422, 5xx and network/timeout, and SecureTokenStore uses flutter_secure_storage. There is no Firebase, no PayPal and no Dynamic Color (`sf_theme.dart:10`). Every dependency in pubspec is used (cupertino_icons is the template default).
> - **Conclusion:** Acceptable for P1.
