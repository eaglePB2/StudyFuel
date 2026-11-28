---
issue_id: "SF-P2-AUTH-101"
name: Malformed response hangs startup
type: Bug
status: Closed
severity: Medium
module: "AUTH"
---
### A 2xx response with an unexpected body leaves the app on the splash spinner forever, or throws an unhandled error on login and register.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Error handling gap
> - **Observation:** AuthRepository._send only converts DioException; _user and _authResult cast the body (body!['user'] as Map, User.fromJson), so a null body, wrong shape or unknown role throws TypeError/FormatException/ArgumentError. SessionNotifier.start catches only ApiException, so state stays SessionLoading with no retry (splash shows Try again only for SessionStartupError). Login and register screens also catch only ApiException, so the error is unhandled and the user gets no banner.
> - **Root Cause:** app/lib/features/auth/data/auth_repository.dart:123-130 (casts), app/lib/features/auth/session_notifier.dart:34-45 (catch ApiException only), app/lib/features/auth/login_screen.dart:67 and register_screen.dart:84 (same)
> - **Impact:** A misconfigured API_BASE_URL, a proxy or captive-portal page answering 200, or a server change (new role, renamed field) makes the app unusable at launch with no way out except clearing app data; auth screens fail silently.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap parsing in _send/_user/_authResult and rethrow as ApiUnknownException, or catch Object in SessionNotifier.start and set SessionStartupError so Try again shows. Add tests with a 200 and garbage body for me(), login and register.

> [!check] 2026-11-28 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Parsing is wrapped in one place: AuthRepository._send decodes the body and rethrows any failure as ApiUnknownException (app/lib/features/auth/data/auth_repository.dart:109-127); _authResult also rejects an empty token (:136-140). SessionNotifier.start now ends in SessionStartupError on any other error, including a throwing token store (app/lib/features/auth/session_notifier.dart:44-47), so Try again shows. Login and register keep catching ApiException only, which is now sufficient. Tests cover seven garbage bodies, startup, and a throwing store (app/test/features/auth/auth_robustness_test.dart:14-60, 225-240, 316+). Verified.
> - **Sign-off:** 
