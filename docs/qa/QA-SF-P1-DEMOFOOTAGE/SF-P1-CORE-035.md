---
issue_id: "SF-P1-CORE-035"
name: States s05-s11 and s16 are correct and repeatable
type: Verification
status: Closed
module: "CORE"
---
### Each demo state builds the right order and can be repeated in any order.
> [!check]  Detailed Verification
> - **Test Case:** Read of `DemoFootage.php:63-104` against `DemoFootageTest.php:98-155` (two rounds).
> - **Result:** s05 paid, s06 ready (token), s07 collected, s09 three paid orders from three other students, s10 preparing, s11 ready (token), s16 paid with a captured fake payment on another student's order; history untouched; every stamp is in the past (AGE vs STEP_MINUTES). s08 and clean aliases clear live orders.
> - **Conclusion:** Verified.
