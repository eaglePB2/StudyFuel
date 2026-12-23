---
issue_id: "SF-P1-CORE-133"
name: "Legend says blue means HTTPS"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The 02 legend labels the blue arrow style "HTTPS / external", but after the SF-P1-CORE-123 fix two blue arrows are labelled HTTP.

## Summary

### Description

`02-containers.svg:110` (src/02-containers.html) labels the blue arrow "HTTPS / external". The app-to-API and admin-browser-to-API arrows (lines 24-25) use the same blue marker and now carry the label HTTP.

### Expected behavior

* The legend and the arrows agree, for example legend "Network call" or "HTTP(S) / external".

### Actual behavior

* Legend implies blue means HTTPS; two blue arrows say HTTP.

### Suggested Action Items

- [ ] `Docs`: reword the legend entry; regenerate the SVG from the src file.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low. Introduced by the fix for SF-P1-CORE-123; the picture is readable because each arrow carries its own label.

**Evidence:** `docs/architecture/02-containers.svg` lines 24-25 and 32-33 (blue, HTTP) against line 110 (legend).

**Not checked:** None

## History

- 2026-12-23: Closed. Diagram 02 legend now reads "HTTP(S) / external"; SVG regenerated with export_svg.py.
