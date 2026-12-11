---
phase: "P1"
module: "CORE"
date: "2026-12-11"
auditor: Ian
bugs: 0
wishlists: 3
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Demo footage tooling

> [!tldr] Executive Summary
> Re-audit 2026-12-11 of fix commit c641c06 (static): verdict PASS. SF-P1-CORE-026 is fixed (password passed by name via the spawn env, argv trimmed in errors, no other leak found). 027 (gitignore) and 029 (early no-overwrite check) are fixed and closed. 028 is partly fixed (recorder stopped on a failed take; chunk-split marker and stop-on-marker remain, now Low). 030 and 031 unchanged.
>
> Original audit 2026-12-11 of commit e52d0c1 (demo footage seeder, `studyfuel:demo-footage` command, Flutter drivers, Playwright spec, runner), static review only (no docker, no database, no emulator). Original verdict FAIL on one bug: the runner puts the per-run admin password into thrown error text and process arguments although its comment says it is never printed (SF-P1-CORE-026, Medium). Safety is otherwise sound: wipe is guarded by APP_ENV=local plus DEMO_FOOTAGE_ALLOW=1, which the runner sets only per exec in the rec1 stack; all data is fictional on @footage.example; admin password comes only from config; counts (5 open stalls, 7-8 foods each, 28/21 days, about 700 orders, refunds, ratings) and states s05-s11/s16 match the brief. Tests: parent reported the Demo test 5 passed; full-suite failures elsewhere are being checked by the parent. Wishlists: output folder not gitignored (027), screenrecord not stopped on failure and marker split risk (028), overwrite check after DB reset (029), wipe guard has no database check (030), shortcut debt and coverage gaps (031). ponytail-review second pass confirmed these and added no new defect. No UI change, so no axe run.

## Overall List
![[SF-P1-DEMOFOOTAGE-00-_Overview.base]]


---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P1-CORE-026]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-027]]
![[SF-P1-CORE-028]]
![[SF-P1-CORE-029]]
![[SF-P1-CORE-030]]
![[SF-P1-CORE-031]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-032]]
![[SF-P1-CORE-033]]
![[SF-P1-CORE-034]]
![[SF-P1-CORE-035]]
![[SF-P1-CORE-036]]
