---
issue_id: "SF-P1-CORE-063"
name: Marks share a canvas, ribbons are one shape
type: Verification
status: Closed
module: "CORE"
---
### The three marks share one `viewBox` with no label, and the PartnerFuel and AdminFuel wordmark lines draw StudyFuel's ribbon paths with their own gradient colours.
> [!check]  Detailed Verification
> - **Test Case:** Read `brand_finish.py` (union canvas, role matching by side and size, uniform scale from the mean height ratio, translate to the old ribbon centre, gradient reused in the reference coordinate space so the transform carries it, stops reversed when the vector direction flips). Read `brand_assets_test.dart`. Viewed `brand/svg/compare.png`.
> - **Result:** `brand_assets_test.dart` passes (inside the 634): one `viewBox` set, no `<text`, app copies equal sources, partner and admin ribbon paths equal the reference set. The compare sheet shows same-size marks, matching chevrons on all three lines, partner and admin ribbon gradients running the same way as their marks (violet or red on top, coral or cyan below). Transforms: partner `scale(1.0016)`, admin `scale(0.7532)`, same transform on the small and big ribbon of a side. Not rerun: `brand_trace.py` (needs numpy and would overwrite the files); the new label-dropping code (`brand_trace.py:293-302`) was read only. Row 1 of the README table matches.
> - **Conclusion:** Verified. Re-run limitation of `brand_finish.py` is SF-P1-CORE-060.
