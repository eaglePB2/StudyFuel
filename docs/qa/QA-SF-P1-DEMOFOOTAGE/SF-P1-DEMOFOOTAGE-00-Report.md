---
phase: "P1"
module: "CORE"
date: "2026-12-15"
auditor: Ian
bugs: 0
wishlists: 7
passes: 10
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Demo footage tooling

> [!tldr] Executive Summary
> Re-audit 2026-12-15 of the delta since the last PASS (branch rebased onto origin/main abcb24c, SF-P7 pickup slots; commits 6d4ffbb pictures and slot-picker drivers, cd03ce3 docs/demo/footage.md), static only (no docker, DB or emulator; tests not run): verdict PASS, no open Bug. The generated GD pictures are deterministic, UUID-named for the /media route, fictional and valid (048). Drivers S03/S04 follow the real slot flow like `checkout_slots_flow_test.dart` (049), and no other driver has a stale finder after the new cart, 'Pickup at' texts and partner 'ASAP' pill (042). footage.md matches the code for states, ports, hours and the server-clock slot window (043); no secret in argv or logs (044). New Low wishlists: Playwright failure output not redacted (045), pictures written to shared storage by the seeder and its test (046), small doc drift (047). 028, 030, 031 are unchanged and still open. No UI change in the app, so no axe run.
>
> Added 2026-12-15 (spotted in footage S03, verdict unchanged): SF-P4-CHKO-116, Low wishlist, the checkout Total is not right-aligned under the item prices (`checkout_body.dart:90`).
>
> Re-audit 2026-12-17: SF-P4-CHKO-116 is fixed and closed (checkout Total and cart Subtotal right-aligned, tests added; counts in this report not recomputed).
>
> Previous: re-audit 2026-12-11 of fix commit c641c06 (static): verdict PASS. SF-P1-CORE-026 is fixed (password passed by name via the spawn env, argv trimmed in errors, no other leak found). 027 (gitignore) and 029 (early no-overwrite check) are fixed and closed. 028 is partly fixed (recorder stopped on a failed take; chunk-split marker and stop-on-marker remain, now Low). 030 and 031 unchanged.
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
![[SF-P1-CORE-045]]
![[SF-P1-CORE-046]]
![[SF-P1-CORE-047]]
![[SF-P4-CHKO-116]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-032]]
![[SF-P1-CORE-033]]
![[SF-P1-CORE-034]]
![[SF-P1-CORE-035]]
![[SF-P1-CORE-036]]
![[SF-P1-CORE-048]]
![[SF-P1-CORE-049]]
![[SF-P1-CORE-042]]
![[SF-P1-CORE-043]]
![[SF-P1-CORE-044]]
