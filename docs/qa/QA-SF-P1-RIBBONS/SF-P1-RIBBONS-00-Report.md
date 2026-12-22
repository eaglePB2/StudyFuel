---
phase: "P1"
module: "CORE"
date: "2026-12-22"
auditor: "Ian"
bugs: 0
wishlists: 1
passes: 4
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (wordmark mark ribbons)

**Verdict: PASS.** Audit of the uncommitted working tree on 46a6f90. Each one-line wordmark now carries its own mark's ribbon (right as in the mark, left mirrored); the affine maths, gradients, viewBoxes, copies and tests are correct. Re-running the generator twice changes nothing. One Low wishlist: a stale backend copy of `studyfuel-mark.svg`, not caused by this change.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-093](SF-P1-CORE-093.md) | backend/public/brand/studyfuel-mark.svg is stale and not refreshed by copies() | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-090](SF-P1-CORE-090.md) | Generator is idempotent |
| [SF-P1-CORE-091](SF-P1-CORE-091.md) | Ribbon geometry and gradients correct |
| [SF-P1-CORE-092](SF-P1-CORE-092.md) | Copies identical, no font in repo |
| [SF-P1-CORE-094](SF-P1-CORE-094.md) | Brand tests pass |

## 4. Scope and method

Files: tools/brand_finish.py, brand/svg and copies, brand_assets_test.dart, brand/README.md, 4 Playwright baselines. Tests: Flutter 24 passed; Pest BrandingTest 5 passed (45 assertions) in stack `sfrib`; Playwright 7/7 and axe 2/2 taken from the brief, not rerun. Diff under 200 logic lines, so no second-pass skill. IDs 083-089 skipped as reserved; 093 and 094 are used in that order of discovery.

## 5. Not checked

Pixel look beyond the supplied baselines; a fresh brand_trace.py run (forbidden, not reproducible).

## 6. Re-audits

None.
