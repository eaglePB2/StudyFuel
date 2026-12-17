---
issue_id: "SF-P4-CHKO-136"
name: Dev-route tests no longer flaky
type: Verification
status: Closed
module: "CHKO"
---
### DevAdvanceHttpTest and DevDemoOrderTest no longer start a php artisan subprocess.
> [!check]  Detailed Verification
> - **Test Case:** Read Pest.php:181-203, DevAdvanceHttpTest.php:87-89, DevDemoOrderTest.php:65-67. Both files drop the Symfony Process import; production false, local and testing true.
> - **Result:** Root cause (60 s Process timeout under load) removed; state is restored in finally. Residual coverage limit is SF-P4-CHKO-130.
> - **Conclusion:** Fix is sound for the stated flake.
