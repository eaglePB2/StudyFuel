---
issue_id: "SF-P1-CORE-172"
name: "SVGs match HTML sources, geometry clear"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Each regenerated SVG has the same text and geometry as its src HTML, and the new shapes do not overlap in the coordinates.

**Test case:** Python compare of `<text>` content and of rect/path/line/text attributes between `src/*.html` and the SVG for 02, 04b, 06, 09; hand check of the new coordinates. No render (Browser tools not available to me).

**Result:** Text lists identical (54, 109, 54, 69). Attribute differences are only colour normalisation and `d-NN-` marker id prefixes from the exporter, the same on unchanged shapes. 02: Scheduler box x100-300 y408-488 clear of the queue box (x380-580); arrow `M300,448 H360 V336 H380` ends on the db box left edge, runs 12 px right of the existing vertical at x348 and 8 px below the y328 line; its label (x270-354, y372-384) sits 6 px left of the vertical. 09: box x296-480 y560-656 is inside the compose frame (to y672); arrow `M296,608 H284 V320 H296` runs 12 px left of the queue and db boxes and 12 px inside the frame edge x272, ends mid-height of db (y320); viewBox 806 holds the host frame (to y724), the two notes (694, 708) and the legend (742-774). Tight but no overlap or clipping.

**Conclusion:** Consistent. Real rendering not checked.
