---
issue_id: "SF-P1-CORE-180"
name: "Citation script catches bad cites"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# `tools/docs/check-citations.mjs` now reports lowercase-directory cites and unclaimed `.php::` text, and still passes the repo (closes 165).

**Test case:** `node tools/docs/check-citations.mjs` on the repo; then a scratch file with `services/orderCapture.php::capture`, `routes/api.php::x`, `Weird.php::` and `backend/app/Models/User.php::nosuchfn`; then a scratch file of valid cites (`backend/app/Models/User.php::canAccessPanel, ::accountStatus`, `app/Models/User.php::canAccessPanel`, `Models/User.php::canAccessPanel`, `Services/OrderCapture.php::capture`, a brace group).

**Result:** Repo run: `OK: 200 citations checked in 43 files`, exit 0. Bad file: exit 1, all four reported (no such file under backend/app twice, the unclaimed `Weird.php::`, the missing function). Valid cites: no false positive on full, `app/` or short forms (the one miss was my own test of a brace group with a function absent from Order.php). The CITE overlap filter stops PARTIAL re-reading the tail of a full path. No new dependency.

**Conclusion:** Pass. Edge cases logged as SF-P1-CORE-179 (prose and URLs).
