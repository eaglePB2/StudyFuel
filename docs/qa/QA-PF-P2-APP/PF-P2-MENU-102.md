---
issue_id: "PF-P2-MENU-102"
name: Repository has no wire-level test
type: Wishlist
status: Open
severity: Medium
module: "MENU"
---
### PartnerMenuRepository is only tested through a fake, so paths, query names and the multipart field are checked by reading, not by a test.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test (contract)
> - **Observation:** No test constructs PartnerMenuRepository (grep for 'PartnerMenuRepository(' in app/test and app/integration_test finds none; PF-P1 has partner_data_test.dart for its repository). I read partner_menu_repository.dart:18-72 against docs/api/partner-menu-v1.md and it conforms (MENU-110), but nothing would fail if a path or the field name image were mistyped.
> - **Root Cause:** The suite fakes the repository, so a typo would pass all 1279 tests and only fail in the integration test, which needs the unmerged API.
> - **Impact:** Silent contract drift is caught late, at integration time.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add partner_menu_data_test.dart with a Dio adapter: assert method, path, query keys, JSON body types and the FormData field name for list, create, update, delete, uploadImage, removeImage and tags, plus PartnerFood.fromJson on the contract sample.
