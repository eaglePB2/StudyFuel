---
issue_id: "SF-P6-PROF-004"
name: PATCH /me rules verified
type: Verification
status: Closed
module: "PROF"
---
### PATCH /me updates name and phone, ignores everything else, and is guarded.
> [!check]  Detailed Verification
> - **Test Case:** ProfileController.php:15, UpdateProfileRequest.php:19-28, ProfileTest.php: name trimmed; all phone forms normalised to +601...; null and empty string clear the phone; blank, null, 101-char and array name and landline, letters and array phone give 422; email, role and avatar_path ignored; unverified student and merchant allowed; 10/min per user (11th gives 429 `throttled`, another user unaffected); 401 and 403 `account_deactivated`. `MalaysianPhone::PATTERN` is shared with register.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract. Register regex and message are identical to before (RegisterTest and the full suite pass).
