---
phase: "P1"
module: "CORE"
date: "2026-11-30"
auditor: Ian
bugs: 2
wishlists: 5
passes: 9
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P1 Foundation — Dev server

> [!tldr] Executive Summary
> Audit 2026-11-30 of the uncommitted diff (backend/Dockerfile, docker-compose.yml, backend/README.md, integration_test helpers and the two flow tests). Verdict FAIL on two open bugs. The server change itself is sound: the FrankenPHP container builds and is healthy, API responses carry Content-Length (20 of 20), plain `:8000` does not trigger auto-HTTPS, and Pest passes (207). The emulator tests are not yet reliable: on a cold-booted emulator (load average 4.5) only 3 of 6 runs passed (auth 1/3, browse 2/3). Failures: a new `typeInto` hit-test race (SF-P1-CORE-013, auth run 3) and two register submits that never reached "Check your email" within 15 s, cause undetermined between app and server (SF-P1-CORE-014, auth run 2 and browse run 2). None were adb/install/emulator faults. Three wishlists: misleading Dockerfile comment (SF-P1-CORE-010), browse test needs same-day seed (SF-P1-CORE-011), helper global state and no HTTP timeout (SF-P1-CORE-012).

> [!check] 2026-11-30 Re-Audit
> SF-P1-CORE-013 and SF-P1-CORE-014 fixed and verified, SF-P1-CORE-010 fixed. Register is 0.49 to 0.55 s (was 2 to 4 s), the queue worker delivers code mail to Mailpit, Pest 207 passed, emulator 6 of 6 passed (SF-P1-CORE-024, SF-P1-CORE-025). Two new wishlists: opcache timestamps-off needs fuller docs (SF-P1-CORE-022, Medium, recommendation: keep it) and the queue service lacks a restart policy and failure notes (SF-P1-CORE-023, Low). SF-P1-CORE-011 and SF-P1-CORE-012 remain open wishlists. Verdict: PASS, no open bugs.

## Overall List
![[SF-P1-DEVSERVER-00-_Overview.base]]


---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
![[SF-P1-CORE-013]]

<div style="page-break-before: always;"></div>

![[SF-P1-CORE-014]]

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P1-CORE-010]]
![[SF-P1-CORE-011]]
![[SF-P1-CORE-012]]
![[SF-P1-CORE-022]]
![[SF-P1-CORE-023]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P1-CORE-015]]
![[SF-P1-CORE-016]]
![[SF-P1-CORE-017]]
![[SF-P1-CORE-018]]
![[SF-P1-CORE-019]]
![[SF-P1-CORE-020]]
![[SF-P1-CORE-021]]
![[SF-P1-CORE-024]]
![[SF-P1-CORE-025]]
