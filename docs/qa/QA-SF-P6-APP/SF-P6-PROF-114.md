---
issue_id: "SF-P6-PROF-114"
name: Avatar router test proves nothing
type: Wishlist
status: Open
severity: Low
module: "PROF"
---
### The test "a new avatar keeps Edit profile pushed" passes with and without the router fix, so it claims coverage it does not give.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** session_refresh_test.dart (second testWidgets) calls updateUser(profileUser(avatar: avatarUrl)) and expects Save to still be on screen. With the router fix reverted this test still passed; only "saving the name pops Edit profile back to Profile" failed.
> - **Root Cause:** The test pumps a session update while Edit is pushed but does not reproduce the flow that flattened the stack, so it cannot detect a regression of the avatar path.
> - **Impact:** False confidence only; redirectInputsChanged unit tests already cover avatar edits and the name test covers the stack behaviour. Low risk.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Make it fail without the fix (drive the real avatar sheet, or assert stack depth) or delete it.
