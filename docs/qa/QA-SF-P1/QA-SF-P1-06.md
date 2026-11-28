---
issue_id: "QA-SF-P1-06"
name: Domain list parsing
type: Verification
status: Closed
module: "CORE"
---
### Env comma list is normalised.
> [!check]  Detailed Verification
> - **Test Case:** ConfigTest.php: ' Uni.EDU ,, student.example.edu ' becomes ['uni.edu','student.example.edu']; default empty env gives [].
> - **Result:** Passes (config/studyfuel.php:9-12).
> - **Conclusion:** Meets requirement 5.
