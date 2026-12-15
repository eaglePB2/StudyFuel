---
issue_id: "SF-P1-CORE-044"
name: No secret in argv or logs after the new commits
type: Verification
status: Closed
module: "CORE"
---
### Re-read `record.mjs` (unchanged since a3071d3) and the new seeder, drivers and doc for credentials.
> [!check]  Detailed Verification
> - **Test Case:** The admin password is generated per run (`record.mjs:27`), passed to docker by name (`:41`), and to Playwright through its env (`:121`); `run()` errors print four args and are redacted (`:30,34`). The new picture code, drivers and `footage.md` carry no credential (only the fictional `demo-footage-pass` constant and the `@footage.example` accounts). dart-defines hold the API URL and a throw-away order code, token and id. One path is not redacted: SF-P1-CORE-045 (Low).
> - **Result:** Verified; SF-P1-CORE-026 stays fixed.
> - **Conclusion:** 
