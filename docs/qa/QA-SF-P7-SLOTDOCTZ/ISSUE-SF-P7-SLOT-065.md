Status: Closed 2026-12-24. Do not post.

Title: [SF-P7-SLOT-065] handedOverLabel campus logic untested

Medium · SLOT

### Description

handedOverLabel (handover_result_sheet.dart:12-22) and statsLine (profile_header.dart:19) changed to campus time, but no test hits the `today` branch or a campus-midnight rollover; statsLine's test cannot tell campus from device zone.

### Expected behavior

* Tests for same campus day, across campus midnight, and a non +08:00 input.

### Actual behavior

* A regression to `toLocal()` passes all tests.

### Suggested Action Items

- [ ] `App`: add the tests above.
