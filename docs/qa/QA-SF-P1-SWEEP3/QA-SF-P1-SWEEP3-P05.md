---
issue_id: "QA-SF-P1-SWEEP3-P05"
name: Dev ports bound to loopback
type: Verification
status: Closed
module: "CORE"
---
### docker-compose.yml publishes the app, Postgres, Mailpit UI and Adminer ports on 127.0.0.1 only (QA-SF-P1-02, fa3886f).
> [!check]  Detailed Verification
> - **Test Case:** docker-compose.yml:10,37,50,56 now read `127.0.0.1:${PORT}:...`; a header comment (lines 2-3) and a root README.md:11-14 section explain the emulator and the physical-device path. `docker ps` on the s3b stack shows 127.0.0.1:8108, :8132, :5448, :8131. curl http://localhost:8108/api/health returns {status:ok,db:ok} here, so `localhost` still resolves for the host tools and e2e (their URLs use `localhost`). The Android emulator reaches the host loopback at 10.0.2.2, which the app defaults to (app_config.dart:4-6); the debug network security config allows cleartext to 10.0.2.2 and localhost (network_security_config.xml:6-8), so the `adb reverse` + `http://localhost:8000/api` path also works. SMTP 1025 was never published.
> - **Result:** Verified by compose output, curl and file reading. Not run: a physical device or an emulator.
> - **Conclusion:** Fixed. One stale doc line remains in app/README.md (logged). Callout added to QA-SF-P1-02.
