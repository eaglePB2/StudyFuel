---
phase: "P7"
module: "SLOT"
date: "2026-12-24"
auditor: "Ian"
bugs: 1
wishlists: 0
passes: 1
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P7 Pickup slots — Slots (API doc lock wording and campus time labels)

**Verdict: PASS (re-audit 2026-12-24).** Audit of commit 2063c26 (base 67c8007). The API doc now matches the code and ADR 0008 (SF-P7-SLOT-015), and no `toLocal(` remains in app/lib; all rendered times go through `campusTime()` (SF-P7-SLOT-041). The code is correct. The one Medium bug (SF-P7-SLOT-065, missing handedOverLabel and statsLine tests) is fixed by new tests; no app/lib change.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P7-SLOT-065](SF-P7-SLOT-065.md) | handedOverLabel campus logic untested | Medium | [draft](ISSUE-SF-P7-SLOT-065.md) |

## 2. Wishlist

None.

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P7-SLOT-066](SF-P7-SLOT-066.md) | Lock wording and campus time verified |

## 4. Scope and method

- Diff: 5 app/lib files, 2 test files, docs/api/pickup-slots-v1.md.
- `flutter analyze`: no issues. `flutter test`: 1765 passed, 0 failed.
- Integration tests not run (no emulator). Axe not applicable (no layout change).

## 5. Not checked

Behaviour on a device set to another zone (covered by unit inputs only).

## 6. Re-audits

2026-12-24 (2063c26): SF-P7-SLOT-015 and SF-P7-SLOT-041 Closed.

2026-12-24 (2063c26 plus uncommitted tests): SF-P7-SLOT-065 Closed. analyze clean, 1769 passed, 0 failed. A first full run had two timing failures (student_shell_test, search_notifier_test) under load; both pass alone and in the next full run, and neither touches changed code.
