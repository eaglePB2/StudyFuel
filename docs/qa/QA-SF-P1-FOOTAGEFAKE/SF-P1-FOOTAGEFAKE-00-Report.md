---
phase: "P1"
module: "CORE"
date: "2026-12-22"
auditor: "Ian"
bugs: 0
wishlists: 5
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (footage recorder fake-driver enforcement and neutral demo screens)

**Verdict: PASS.** Re-audit 2026-12-22 of both changes in the uncommitted tree. Change 1 (recorder pins) stays PASS and wishlist 095 and 097 are fixed. Change 2 rewords the dev payment page, ids and the admin Driver entry so S04 and S16 show no "fake" or "PayPal". No bug found. Internal keys, routes and class names are unchanged. Three Low wishlist items remain open (096, 102, 103); S04 and the integration tests were not run on an emulator.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-095](SF-P1-CORE-095.md) | Doc says queue checked before reset (closed) | Low | None |
| [SF-P1-CORE-096](SF-P1-CORE-096.md) | Compose-file test skips where tests run | Low | None |
| [SF-P1-CORE-097](SF-P1-CORE-097.md) | Mail pin leaves other MAIL vars (closed) | Low | None |
| [SF-P1-CORE-102](SF-P1-CORE-102.md) | Old FAKE- payment pages now 404 | Low | None |
| [SF-P1-CORE-103](SF-P1-CORE-103.md) | Stale fake PayPal wording in tests | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-098](SF-P1-CORE-098.md) | Dev stack unchanged |
| [SF-P1-CORE-099](SF-P1-CORE-099.md) | Pins beat backend .env |
| [SF-P1-CORE-100](SF-P1-CORE-100.md) | Demo student email config safe |
| [SF-P1-CORE-101](SF-P1-CORE-101.md) | Runner syntax and secret handling |
| [SF-P1-CORE-104](SF-P1-CORE-104.md) | No fake or PayPal on S04 and S16 |
| [SF-P1-CORE-105](SF-P1-CORE-105.md) | Demo card page escaping is safe |
| [SF-P1-CORE-106](SF-P1-CORE-106.md) | Pay link regex matches only Pay |

## 4. Scope and method

Files: tools/demo-footage/compose.rec.yml, record.mjs, DevDemoOrderController.php, config/studyfuel.php, DemoFootageTest.php, docs/demo/footage.md. `node --check` passed. Pest results (Demo and DevDemoOrder suites, end-to-end `record.mjs S16`, preflight abort) are the caller's; I did not run Pest (no PHP on host, no stacks to be started). No UI changed, so no axe run. Diff under 200 logic lines, so no second-pass skill. One `shortcut:` comment found, logged as 096. IDs continue from 095.

## 5. Not checked

Change 2: S04 and every integration test on an emulator (none started); axe on the dev page (not a product screen, no spec); an old database with `FAKE-` rows. A queue container with the wrong driver; a stack with a real-SMTP `.env`; the compose-file test actually executing.

## 6. Re-audits

- 2026-12-22: 095 and 097 closed, 096 still open (skip comment now honest, test still always skips). Change 2 audited: 0 bugs, new items 102 and 103 (wishlist) and 104-106 (verified). Pest (Demo, Checkout, Orders, Admin/OrdersScreen, DevDemoOrder, Slots: 468 passed), `flutter analyze integration_test` and `record.mjs S16` are the caller's results; I read the diff and grepped, and ran no tests.
