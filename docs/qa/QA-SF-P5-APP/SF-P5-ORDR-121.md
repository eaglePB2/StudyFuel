---
issue_id: "SF-P5-ORDR-121"
name: Delta a11y fixes and advanceOrder
type: Verification
status: Closed
module: "ORDR"
---
### The impeccable P2 fixes and the advanceOrder helper work with no regression in existing tests.
> [!check]  Detailed Verification
> - **Test Case:** Read `git diff HEAD` and the untracked app/test/integration_support/advance_order_test.dart. Checked item-named labels (sf_rating_input.dart:77-87, order_item_rating_line.dart), the save announcement and focus request (order_item_rating_line.dart:97-108), SfButton semantics (sf_button.dart:99-111), spokenCode (orders_format.dart:22-27) and its two uses, advanceOrder/backendOrigin. Ran flutter analyze in app/ and app/widgetbook, and flutter test in app/.
> - **Result:** The focus request runs in a post-frame callback behind `mounted`, and `_editFocus` is disposed in dispose(), so it is safe after dispose. The announcement comes after the `mounted` check and is a no-op platform message without a screen reader. Unnamed SfButtons keep the old semantics. The renamed comment field matches the updated integration test ('Comment for Cheese Fries (optional)'); no other finder uses the old label. spokenCode('SF-7K3Q9P') gives 'S F, 7, K, 3, Q, 9, P'; a code with no hyphen or an empty string does not throw. backendOrigin handles /api, /api/ and bare origins. advanceOrder throws on non-200 and closes the client in finally. No secrets. flutter analyze: no issues in app/ and app/widgetbook. flutter test in app/: 982 passed, 0 failed.
> - **Conclusion:** No bug found. Not run: integration tests (backend route not in this tree, see ORDR-117), device and TalkBack tests, Widgetbook Playwright spec.
