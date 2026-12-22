---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 0
wishlists: 5
passes: 4
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (integration stack it1)

**Verdict: PASS.** Audit of `git diff main...HEAD` (2 commits, f1cdbff and fd10191). The dedicated `it1` compose project is isolated from `studyfuel` and `rec1`, the fake payment driver is pinned and checked on app and queue, and the test fixes keep their assertions. No bug found. Five wishlist items: stale-code trap from opcache, runner argument and exit handling, a changed helper target, `MAIL_URL: ""` breaking mail in rec1 (confirmed by code reading), and no test pinning `compose.it.yml`. Emulator evidence (22/22 over two passes) is the builder's; I did not rerun it.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-112](SF-P1-CORE-112.md) | it1 stale backend code trap | Low | None |
| [SF-P1-CORE-113](SF-P1-CORE-113.md) | Runner arguments and exit codes | Low | None |
| [SF-P1-CORE-114](SF-P1-CORE-114.md) | pumpUntilHittable taps different match | Low | None |
| [SF-P1-CORE-115](SF-P1-CORE-115.md) | rec1 mail broken by MAIL_URL empty | Medium | None |
| [SF-P1-CORE-116](SF-P1-CORE-116.md) | compose.it.yml has no pinning test | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-117](SF-P1-CORE-117.md) | Isolation and fake driver enforced |
| [SF-P1-CORE-118](SF-P1-CORE-118.md) | Test fixes keep their assertions |
| [SF-P1-CORE-119](SF-P1-CORE-119.md) | No stale FakePayPalPage references |
| [SF-P1-CORE-120](SF-P1-CORE-120.md) | README matches the runner |

## 4. Scope and method

Files: tools/integration/{run.mjs,compose.it.yml,zz-it.ini}, app/README.md, app/integration_test/** (14 files, 255 added lines). Read against docker-compose.yml, tools/demo-footage/compose.rec.yml, backend/config/{services,mail}.php, the Laravel MailManager and DemoFootageTest. Ran `node --check tools/integration/run.mjs` (ok) and `docker compose -p it1 -f docker-compose.yml -f tools/integration/compose.it.yml config` with the runner's ports (merged config only; no container started). Diff is over 200 lines but about 125 are one runner script, read in full, so no second-pass skill. No `shortcut:` comments. Not a refactor. No app UI changed, so no axe run. Report folder is `docs/qa/QA-SF-P1-ITSTACK/`. IDs continue from 111.

## 5. Not checked

The emulator runs and the 22/22 result (builder's log `run5.log`). `flutter analyze` and the 1761 unit tests (builder's numbers). Behaviour of the rec1 stack (not touched). Linux or macOS use of the runner. Whether the checkout tests can pass between 23:00 and midnight (the guard is read, not exercised).

## 6. Re-audits

None yet.
