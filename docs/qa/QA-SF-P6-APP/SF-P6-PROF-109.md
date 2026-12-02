---
issue_id: "SF-P6-PROF-109"
name: Contract conformance
type: Verification
status: Closed
module: "PROF"
---
### profile_repository.dart matches docs/api/profile-v1.md, which is identical to the main checkout copy.
> [!check]  Detailed Verification
> - **Test Case:** Read the repository, models and screens against the contract.
> - **Result:** PATCH /v1/me sends name and phone (null clears; empty field maps to null, edit_profile_screen.dart:188). PUT /v1/me/password sends current_password, password, password_confirmation, returns on 204 and never touches the token, so this session stays. POST /v1/me/avatar sends multipart field avatar. DELETE /v1/me/avatar. GET /v1/me/stats unwraps data and is shown only in the student Profile tab. 422 field errors map to fields through applyApiError, current_password included (change_password_screen.dart:345-348); avatar errors show in the sheet (avatar_sheet.dart:54). Returned Users feed SessionNotifier.updateUser (subject to PROF-101 and 102). User.avatar_url is parsed. profile_data_test.dart asserts bodies, the multipart key, 422 and an undecodable body.
> - **Conclusion:** Contract met. The two lifecycle gaps are logged as PROF-101 and PROF-102.
