---
issue_id: "SF-P1-CORE-080"
name: CORE-047 doc drift already fixed
type: Verification
status: Closed
module: "CORE"
---
### The three drifts reported in 047 no longer exist in `docs/demo/footage.md`.
> [!check]  Detailed Verification
> - **Test Case:** Compared `docs/demo/footage.md:13, 23, 33-36` with `record.mjs:3, 181`.
> - **Result:** The table now has an `ffprobe` column; `--keep-stack` is documented (and what it does); the time window is "00:00 to about 23:00" with the reason. No doc edit is in this diff.
> - **Conclusion:** The builder's claim is true; 047 can be closed in the DEMOFOOTAGE folder by whoever owns it.
