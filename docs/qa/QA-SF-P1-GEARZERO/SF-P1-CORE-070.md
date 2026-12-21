---
issue_id: "SF-P1-CORE-070"
name: viewBox fit and copies consistent
type: Verification
status: Closed
module: "CORE"
---
### Letters and ribbons sit inside every viewBox with about 4 px padding, and the variants and copies are consistent.
> [!check]  Detailed Verification
> - **Test Case:** Computed exact bounds of the letter paths (fontTools `BoundsPen` on the path data) and of each ribbon after its transform, against the viewBox; reran `tools/brand_variants.py` in a scratch copy and compared; `cmp` of the six copies.
> - **Result:** StudyFuel: viewBox x 99.5-562.4, y 119.0-207.2; letters 154.3-504.3 x 144.3-193.0; ribbons 103.6-558.4 x 123.0-203.3. PartnerFuel: x 51.5-613.1, y 119.5-207.9; letters 105.5-555.0; ribbons 55.5-609.1. AdminFuel: x 66.3-429.6, y 90.3-158.7; letters 110.2-384.4; ribbons 70.4-425.6. Nothing clipped; pad 4.0-4.1 on all sides. `brand_variants.py` reproduces all lettered files byte for byte (the two `*-mark-on-dark` differences are CRLF only; marks are untouched). `app/assets/brand` and `backend/public/brand` copies are byte-identical to `brand/svg`. Aspect ratio changes (StudyFuel 5.55 to 5.25, PartnerFuel 6.64 to 6.35) have no hard-coded ratio consumers (grep of app/lib, backend, e2e).
> - **Conclusion:** Geometry, variants and copies are consistent. Rendering was not eyeballed (not required).
