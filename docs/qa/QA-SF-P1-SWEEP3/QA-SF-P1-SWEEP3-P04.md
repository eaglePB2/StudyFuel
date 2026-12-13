---
issue_id: "QA-SF-P1-SWEEP3-P04"
name: NUL and control characters now 422
type: Verification
status: Closed
module: "CORE"
---
### Food name/description, shop name/description/address, register and profile name, device_name and browse q refuse NUL and control characters with 422 and store nothing (PF-P2-MENU-012, PF-P3-STOR-003, 081bfc6).
> [!check]  Detailed Verification
> - **Test Case:** app/Rules/NoControlCharacters.php:16-22: byte-wise regex without the /u flag, `[\x00-\x1F\x7F]` (single-line fields) or, with `allowNewlines`, the same minus tab, LF and CR (description fields). Probed in the s3b container: NUL, ESC, CR and trailing NUL are caught; the multi-byte UTF-8 text of other scripts cannot match because its bytes are all >= 0x80. Rule order puts it before the unique-name closures (FoodRequest.php:19, StoreRequest.php:17), so the NUL truncation that dodged the unique-name check (STOR-003) is closed. ControlCharactersTest.php:9-73 covers POST and PATCH, asserts the stored row is unchanged, and checks newlines pass in descriptions. Docs match: partner-menu-v1.md:74-75, partner-store-v1.md:54-56, auth-v1.md:52, profile-v1.md:36, browse-v1.md:57. Remaining gaps are logged separately.
> - **Result:** Pest ControlCharactersTest: pass (in 89 passed). Browse q: 'na<TAB>si' and 'na<LF>si' now 422; leading or trailing tab is trimmed first and still 200. Not caught on purpose or by gap: see the Wishlist items.
> - **Conclusion:** Fixed for the reported fields. Callouts added to PF-P2-MENU-012 and PF-P3-STOR-003.
