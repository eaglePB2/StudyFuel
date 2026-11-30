---
issue_id: "SF-P3-SRCH-109"
name: Search debounce, tags, paging, races
type: Verification
status: Closed
module: "SRCH"
---
### Search debounce, tag filter, paging and stale-response handling are correct.
> [!check]  Detailed Verification
> - **Test Case:** Read search_notifier.dart, search_screen.dart, search_tags_section.dart; mutated the stale-response guard and the debounce value.
> - **Result:** 350 ms debounce with trimmed repeat suppression, multi-select tags sent as tags[] (any match), next page appended on scroll, load-more error has its own retry, no sort UI, generation counter drops stale responses, ref.mounted guards disposal, timer cancelled and controllers disposed. Removing 'gen == _generation' made search_notifier_test fail; changing 350 to 5 made search_screen_test fail.
> - **Conclusion:** Race handling is correct and the tests assert behaviour.
