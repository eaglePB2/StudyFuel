---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 2
wishlists: 5
passes: 6
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (README showcase and docs fact-check)

**Verdict: PASS (re-audit 2026-12-23).** The README rewrite, the new case study, ADR 0001, the APP_URL section and the ten API contract edits are accurate against the code, and no secret, personal data or mismatched caption was found. The two factual slips found in the first audit (Playwright count 36 vs 38; "no automated tests" for 2023-24) are fixed and closed. Five wording items are Wishlist. The Pest, Flutter and integration figures are external inputs and were not re-run.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-140](SF-P1-CORE-140.md) | README and case study say 36 Playwright tests; 38 run | Medium | None |
| [SF-P1-CORE-141](SF-P1-CORE-141.md) | Case study says 2023-24 had no automated tests; stubs exist | Medium | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-142](SF-P1-CORE-142.md) | Hard-coded QA folder count and "ends in" wording | Low | None |
| [SF-P1-CORE-143](SF-P1-CORE-143.md) | Integration run date said to be unknown | Low | None |
| [SF-P1-CORE-144](SF-P1-CORE-144.md) | Screenshot data is footage seed, caption says demo seed | Low | None |
| [SF-P1-CORE-145](SF-P1-CORE-145.md) | Case study lesson on line numbers is stale | Low | None |
| [SF-P1-CORE-146](SF-P1-CORE-146.md) | Payment driver restart advice differs between docs | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-147](SF-P1-CORE-147.md) | Relative links resolve (architecture page pending) |
| [SF-P1-CORE-148](SF-P1-CORE-148.md) | ADR 0001 matches Dockerfile and compose; SF-P1-CORE-084 acceptance met |
| [SF-P1-CORE-149](SF-P1-CORE-149.md) | 35 docs/api statements match the code; SF-P4-CHKO-141 acceptance met |
| [SF-P1-CORE-150](SF-P1-CORE-150.md) | APP_URL section lines and conclusion correct |
| [SF-P1-CORE-151](SF-P1-CORE-151.md) | Comment-only edits are comment-only; SF-P1-CORE-103 met |
| [SF-P1-CORE-152](SF-P1-CORE-152.md) | README and case study facts, images and placeholder hold |

## 4. Scope and method

Uncommitted worktree diff on branch claude/wonderful-spence-d0b562 (HEAD fc358dd): README.md, docs/case-study.md, docs/images/*.png, docs/decisions/0001, docs/api/*.md (10 files), backend/README.md, app/README.md, docs/demo/footage.md and two comment edits. Documentation only: no UI changed, so no axe run, not a refactor, no `shortcut:` comments; under 200 changed lines of code, so no second-pass skill. Counted: 36 `test(` sites in 6 e2e/admin specs, 11 integration files, 47 QA folders. Read the code behind about 35 API statements and every APP_URL citation. Converted the 2023-24 .doc files with Word (read-only copies) to check the old facts; read `legacy/` read-only. Opened the three PNGs. Ran a link and anchor checker and `php -l` in a container. Issue acceptance checked: SF-P1-CORE-084, SF-P1-CORE-103, SF-P4-CHKO-141 (the three issue files were not edited). IDs continue at 140.

## 5. Not checked

Pest 1534 passed + 1 skipped (2026-12-22), Flutter 1761 (2026-12-23) and integration 22/22 (builder's log, per QA-SF-P1-ITSTACK): external, not re-run. `playwright test --list` (no node_modules). The Pest and Flutter suites for the two comment edits. Whether the legacy Breeze tests run. Laravel `SetRequestForConsole` source. `docs/architecture/README.md` (does not exist yet, parallel session). Rendering of the README on GitHub.

## 6. Re-audits

- 2026-12-23: SF-P1-CORE-140 and SF-P1-CORE-141 Closed (38 tests in 6 files confirmed by `playwright test --list`; case study reworded to default scaffold tests, verified against `legacy/`). Only README.md and docs/case-study.md changed since c3083ed. Wishlist items 142-146 unchanged and open. Verdict PASS.
