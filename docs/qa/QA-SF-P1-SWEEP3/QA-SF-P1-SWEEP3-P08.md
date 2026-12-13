---
issue_id: "QA-SF-P1-SWEEP3-P08"
name: app README still advises LAN IP
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### app/README.md tells a physical-device tester to use the PC's LAN IP, which the new loopback binding and the debug network config both refuse.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Stale documentation
> - **Observation:** app/README.md:22-25 shows `flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000/api`. Since fa3886f the API is bound to 127.0.0.1 (docker-compose.yml:10), so that address is refused. Even before, the debug network security config allows cleartext only to 10.0.2.2 and localhost (network_security_config.xml:6-8), so the LAN IP over http was blocked on Android. The correct steps are in the root README.md:13-14 (`adb reverse tcp:8000 tcp:8000`, `API_BASE_URL=http://localhost:8000/api`). app/ was out of this sweep's scope.
> - **Root Cause:** The fix updated the root README but not the app README.
> - **Impact:** A new developer following app/README.md cannot reach the backend from a phone.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Replace the LAN-IP example in app/README.md:22-25 with the `adb reverse` steps (or link to README.md 'Local ports').
