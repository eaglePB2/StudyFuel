---
issue_id: "SF-P1-CORE-025"
name: Emulator runs 6 of 6 pass
type: Verification
status: Closed
module: "CORE"
---
### Alternating auth and browse integration runs all passed on the emulator after the fixes.
> [!check]  Detailed Verification
> - **Test Case:** Demo seed run first, then auth and browse alternating 3 times each on emulator-5554 (load average 0.02); judged by "All tests passed!". Evidence: ![[evidence/it-reaudit-summary.txt]]
> - **Result:** auth 56 s, 52 s, 52 s; browse 47 s, 47 s, 46 s (wall clock including Gradle); 6 of 6 passed, against 3 of 6 before. The emulator was already booted and idle; the first audit used a cold boot.
> - **Conclusion:** Both failure classes (hit-test race, slow register) are gone in this sample. Six runs is a small sample, but the earlier failure rate was 50 percent.
