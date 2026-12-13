---
issue_id: "SF-P3-CORE-122"
name: Placeholder, slot and semantics
type: Verification
status: Closed
module: "CORE"
---
### Null, empty, loading and error show the placeholder in a fixed slot, and the card labels are unchanged.
> [!check]  Detailed Verification
> - **Test Case:** `sf_network_image_test.dart`: null and empty url, pending provider (slot stays 80x80), loaded image (size unchanged, `BoxFit.cover`), broken provider, unreachable url (placeholder, no real network), semantics silent by default and one `isImage` label when given. `sf_food_card_test.dart` and `sf_merchant_card_test.dart` photo cases, `home_screen_test.dart`. Decode size at DPR 3 is 168 for a 56 slot.
> - **Result:** Pass. Full suite 1596 passed, 0 failed (run by QA). `flutter analyze`: no issues. Slot is a fixed `SizedBox`, so no layout jump; a loaded image is excluded from semantics, so cards announce once.
> - **Conclusion:** Behaviour verified for square slots (list cards). The hero distortion is SF-P3-CORE-119.
