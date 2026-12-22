---
issue_id: "SF-P1-CORE-085"
name: "Thin margin over cold start"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The 300 s start-period leaves about 56 s of margin over the measured 244 s cold start.

## Summary

### Description

A slower machine or busier VM than the one measured can exceed 300 s. After the start-period, three failed probes mark `app` unhealthy and the `queue` service does not start.

### Expected behavior

* The comment in backend/Dockerfile:17-19 states that 300 s is a measured-plus-margin guess, so a developer knows which number to raise.

### Actual behavior

* The comment says "up to ~4 min" with no note on what happens beyond 300 s.

### Potential Impact

* Rare: a very slow first boot ends as unhealthy; the app recovers by itself and a second `up -d` fixes the queue.

### Suggested Action Items

- [ ] `Backend`: add one sentence on what to change if the first request exceeds 300 s, or accept as is.

## Detail

**Issue classification:** Wishlist, Low. One measured data point.

**Root cause:** Fixed start-period, matching php-dev.ini:8 (also 300 s).

**Evidence:** Brief: 244 s first `/up` after reboot.

**Not checked:** Other machines.

## History
