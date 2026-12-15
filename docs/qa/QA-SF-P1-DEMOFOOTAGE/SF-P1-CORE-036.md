---
issue_id: "SF-P1-CORE-036"
name: Marker protocol and driver match the runner
type: Verification
status: Closed
module: "CORE"
---
### Flutter driver markers and runner agree.
> [!check]  Detailed Verification
> - **Test Case:** Compared `demo_support.dart:45-58` with `record.mjs:92-103`, and the driver S01-S14 flow with the state each shot needs.
> - **Result:** Driver prints `@@REC start`/`stop`; runner starts screenrecord on the first and flags the second; dart-defines ORDER_CODE/TOKEN/ID line up with the state JSON; shot ids S01-S14 do not prefix each other so `--plain-name` is exact; nothing existing is overwritten. Not run (no emulator or docker allowed).
> - **Conclusion:** Verified statically; robustness gaps in SF-P1-CORE-028/029.
