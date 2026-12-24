---
phase: "P7"
module: "SLOT"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 1
passes: 1
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P7 Pickup slots — Slots (slot time zone fix)

**Verdict: PASS.** Audit of the uncommitted app/ diff on claude/sf-p7-slottz-fb0567 (base af69171) fixing SF-P7-SLOT-002. `slotTime` now renders `time.toUtc().add(kCampusUtcOffset)` (8 h), so slot labels no longer follow the phone zone. All six label sites go through `slotTime`. SF-P7-SLOT-002 is closed. One Low wishlist covers other time labels that still use `toLocal()` (not slot labels).

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P7-SLOT-041](SF-P7-SLOT-041.md) | Other time labels still use the device zone | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P7-SLOT-040](SF-P7-SLOT-040.md) | Every slot label renders campus time through slotTime |

## 4. Scope and method

- Diff: app/lib/core/config/app_config.dart, app/lib/features/orders/orders_format.dart, 6 test/fixture files.
- `flutter analyze`: no issues. `flutter test`: 1762 passed, 0 failed. `TZ=America/New_York flutter test test/features`: 1107 passed (Dart on Windows may ignore TZ, so this run is not the proof; the unit test is).
- Proof of non-+08:00 input: orders_format_test.dart slotTime test feeds +08:00, UTC and -07:00 instants, all giving the same label, plus a day rollover (16:05 UTC gives 00:05).
- Fixtures now use explicit +08:00 strings or UTC instants, so no test depends on the host zone.
- Fixed offset trade-off: correct while the campus has no DST; the constant must match backend `STUDYFUEL_TIMEZONE`.

## 5. Not checked

Axe not run (no layout change). The constant is not checked against the backend config at build time.

## 6. Re-audits

2026-12-24 (af69171 + working tree): SF-P7-SLOT-002 Closed.
