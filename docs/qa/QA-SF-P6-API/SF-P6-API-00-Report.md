---
phase: "P6"
module: "API"
date: "2026-12-02"
auditor: Ian
bugs: 0
wishlists: 4
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---

# SF-P6 Profile & Support — Profile API

> [!tldr] Executive Summary
> Audit 2026-12-02 of the uncommitted backend changes against docs/api/profile-v1.md. Verdict PASS, no open bugs. Every contract rule is implemented and tested: PATCH /me, PUT /me/password (current token kept, others revoked), POST/DELETE /me/avatar (GD, 512x512 JPEG, no EXIF, old file deleted, 422 for undecodable files), GET /avatars/{file} (UUID-only route, traversal gives 404, immutable cache), GET /me/stats (student only, 403 forbidden), avatar_url on every User response built from the request host, throttles 10/5/10 per user, no verified middleware, active account enforced, no storage:link. Register behaviour is unchanged after the phone pattern extraction. Dockerfile adds gd. Tests assert real outcomes (pixel colours, file counts, bytes, status codes). Full suite: 584 passed (2214 assertions). ponytail-review second pass confirmed three wishlists: EXIF orientation not applied (known, Medium), the 16 MP cap missing from the contract (known), and an unguarded currentAccessToken()->id. The two builder `shortcut:` comments are logged as PROF-001 and PROF-002 (debt).

> [!check] 2026-12-02 Re-Audit
> Verdict PASS. SF-P6-PROF-001 (EXIF orientation) is fixed and closed: orientation table 2-8 verified against the EXIF spec, invalid values and non-JPEG are no-ops, output unchanged (512x512 JPEG, no metadata), tests would fail on a wrong table. One new Low wishlist, SF-P6-PROF-009 (ext-exif not in composer.json). Other wishlists unchanged. Full suite: 597 passed (2247 assertions).

## Overall List
![[SF-P6-API-00-_Overview.base]]

---
<div style="page-break-before: always;"></div>

## 🔴 1. Critical Bugs
None.

<div style="page-break-before: always;"></div>

## 🟡 2. UX & Refactoring Wishlists
![[SF-P6-PROF-001]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-002]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-003]]

<div style="page-break-before: always;"></div>

![[SF-P6-PROF-009]]

<div style="page-break-before: always;"></div>

## 🟢 3. Verified Behaviours
![[SF-P6-PROF-004]]

![[SF-P6-PROF-005]]

![[SF-P6-PROF-006]]

![[SF-P6-PROF-007]]

![[SF-P6-PROF-008]]
