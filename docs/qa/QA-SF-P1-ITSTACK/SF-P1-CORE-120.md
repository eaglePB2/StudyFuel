---
issue_id: "SF-P1-CORE-120"
name: "README matches the runner"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# `app/README.md` "Integration test" matches `run.mjs` and `compose.it.yml`.

**Test case:** Compared each README claim with the code and the merged compose config.

**Result:** Ports 8107, 5447, 8130; fake driver on app and queue; preflight exit 2; exit 3 for 23:00-24:00 Kuala Lumpur; `migrate:fresh --seed`, `PartnerSalesDemoSeeder`, `studyfuel:demo-refunded-order`; `Kopi O` hidden only for `partner_menu_flow_test.dart`; cache cleared per file; `--dart-define` values; `--no-up`; `down`/`down -v`; env overrides `FLUTTER`, `ADB`, `DEVICE`. All match. Gap: the restart note (SF-P1-CORE-112). "Node 22+" and the login throttle of 5 a minute are not checked against anything in the repo.

**Conclusion:** Pass with the gap logged.
