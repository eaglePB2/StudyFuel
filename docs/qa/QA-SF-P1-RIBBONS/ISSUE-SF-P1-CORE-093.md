Title: [SF-P1-CORE-093] Stale studyfuel-mark copy in backend

Low · CORE

### Description

`backend/public/brand/studyfuel-mark.svg` differs from `brand/svg/studyfuel-mark.svg`, and `copies()` in `tools/brand_finish.py` never refreshes it. It is used as the favicon and logo on the invite page.

### Expected behavior

* The backend copy equals the source, or the README states it is separate.

### Actual behavior

* The files differ (8 lines).

### Suggested Action Items

- [ ] `Decision`: refresh the copy and add it to `copies()`, or leave it.

### Screenshots

None (file diff).

### References

- Report items: [SF-P1-CORE-093](SF-P1-CORE-093.md)
- Found in: QA round 2026-12-22, comparing copies
