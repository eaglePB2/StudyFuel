# Remaining wishlist, app code (2026-12-10)

Open items whose code lives in `app/`, after the sweep fixes (commits 818ccfa to fe76cc3) and the re-check. Ranked by user impact. Effort: S under 1 h, M 1 to 3 h, L more. Same-ID duplicates in backend folders (AF-P2-SHOP-003, AF-P3-ORDR-004) are listed here only for the `QA-*-APP` copy.

Closed in the re-check (not by a fix): SF-P5-ORDR-117 (docs/api/orders-v1.md:103). Axe items AF-P1-CORE-008, AF-P2-CORE-007, AF-P3-CORE-001, AF-P4-CORE-001 are e2e-owned and were left to the backend session.

## Student-visible, can mislead or block
| # | ID | Issue | Effort | Where |
|---|---|---|---|---|
| 1 | SF-P4-CART-105 | Cart has no 20-line cap; the server rejects at checkout and the screen offers only Try again, which cannot succeed | S | `lib/features/cart/cart_notifier.dart:48` (add), `checkout_screen.dart:41-47` |
| 2 | PF-P3-STOR-101 | Student pause badge and disabled Add button never expire when `paused_until` passes | S | `lib/features/browse/merchant_status.dart:8`, `lib/features/cart/add_to_cart_bar.dart:42,105` |
| 3 | SF-P4-CHKO-107 | `/checkout/pay` renders a blank Scaffold when idle (restored or deep link) and never leaves | S | `lib/features/checkout/payment_screen.dart:39` |
| 4 | SF-P4-CHKO-106 | `setState` after dispose from a late web-view progress event (debug assertion) | S | `lib/features/checkout/payment_web_view.dart:43` |
| 5 | SF-P5-ORDR-108 | Clearing a rating comment omits the field; works only if the server replaces fully | S | `lib/features/orders/data/orders_repository.dart:63` |
| 6 | SF-P5-ORDR-115 | A poll while `loadingMore` or `loadMoreError` collapses the list to page 1 | S | `lib/features/orders/providers/paged_notifier.dart:84` |
| 7 | SF-P5-ORDR-105 | Empty list in error state: every poll flips the error view to a skeleton (the page-reset half is fixed) | S | `paged_notifier.dart:57-64,84` |
| 8 | SF-P3-CORE-102 | Food and merchant cards always show the placeholder, `image_url` unused | M | `lib/core/components/sf_food_card.dart:83`, `lib/features/browse/food_summary_card.dart:15`, `home_partners_section.dart` |
| 9 | SF-P6-PROF-105 | Log out has no confirmation | S | `lib/features/profile/profile_screen.dart:62` |
| 10 | SF-P6-PROF-107 | "Member since" uses the phone time zone, contract says +08:00 | S | `lib/features/profile/profile_header.dart:18` |
| 11 | SF-P2-AUTH-104 | Resend locked 60 s on entry even when arriving from login | S | `lib/features/auth/verify_email_screen.dart:34-37` |
| 12 | SF-P3-SRCH-105 | "Clear filters" shown for an empty catalogue | S | `lib/features/browse/search_screen.dart:106-112` |
| 13 | SF-P3-FOOD-106 | 404 handling depends on the `not_found` body code, not the status | S | `lib/features/browse/browse_messages.dart:9,32`, `lib/core/api/api_client.dart` |
| 14 | SF-P3-CORE-103 | Bare `/foods` and `/merchants` have no route; deep-linked detail has nothing under it | S | `lib/core/router/redirect.dart:13-14`, `app_router.dart:105-110` |
| 15 | SF-P5-ORDR-106 | Switching Active/History discards the loaded list | S | `lib/features/orders/orders_screen.dart:61,97` |
| 16 | SF-P5-ORDR-104 | Rating edit has no Cancel | S | `lib/features/orders/order_item_rating_line.dart:58-66,94-125` |
| 17 | SF-P5-FOOD-109 | Reviews sit at the very end of the food page; imports clockProvider from checkout | S | `lib/features/browse/food_details_body.dart:72-73` |
| 18 | SF-P1-APP-10 | Order card code wraps mid-code at 2.0 text scale | S | `lib/core/components/sf_order_card.dart:57-73` |
| 19 | AF-P2-FAQ-002 | A cache write failure turns a good FAQ response into an error | S | `lib/features/profile/data/faq_repository.dart:47-55` |
| 20 | SF-P6-FAQ-108 | FAQ contact address is fictional but shown as real | S | seeded in `backend/database/migrations/2026_12_07_100100_create_faq_tables.php:14` (admin-editable since AF-P2; still plain text, not tappable) |

## Accessibility
| # | ID | Issue | Effort | Where |
|---|---|---|---|---|
| 21 | SF-P5-ORDR-118 | Edit button loses focus semantics, so focus request is not announced | S | `lib/core/components/sf_button.dart:109-114`, `order_item_rating_line.dart:105-108` |
| 22 | SF-P5-ORDR-107 | Timeline current step is not announced | S | `lib/features/orders/order_status_timeline.dart:52,72` |
| 23 | SF-P5-ORDR-120 | Spoken order code hides text selection and copy | S | `lib/features/orders/order_pickup_panel.dart:32-34` |
| 24 | AF-P3-ORDR-003 | Refunded status shares the Collected colour (accessible, text and icon differ; design only) | S | `lib/core/tokens/order_status.dart:33-35` |

## Partner (PartnerFuel) behaviour
| # | ID | Issue | Effort | Where |
|---|---|---|---|---|
| 25 | PF-P1-ORDR-103 | Typed code submitted while a scan is in flight is silently ignored | S | `lib/features/merchant_orders/scanner/merchant_scan_screen.dart:100-107` |
| 26 | PF-P1-ORDR-104 | New-order alert diffs only the loaded pages, can miss or re-fire after a handover | M | `lib/features/merchant_orders/new_order_alert.dart:75-88` |
| 27 | PF-P1-ORDR-106 | Malformed QR token gives Retry that loops | S | `scanner/handover_result_sheet.dart:76-85`, `merchant_scan_screen.dart:117-119` |
| 28 | PF-P2-MENU-105 | Deleting an already deleted food stays on the form | S | `lib/features/merchant_menu/food_form.dart:290-296` |
| 29 | PF-P2-MENU-106 | Filter change keeps old rows under the new chip; every error reads "Offline" | S | `lib/features/merchant_menu/providers/partner_menu_providers.dart:285-296`, `merchant_menu_screen.dart:97-109` |
| 30 | PF-P3-STOR-102 | Phone clock skew hides a pause on the partner chip | M | `lib/features/merchant_store/providers/partner_store_providers.dart:25-33` |
| 31 | PF-P3-STOR-103 | Orders chip row takes 48 dp permanently on small phones | S | `lib/features/merchant_orders/merchant_orders_screen.dart:89-99` |
| 32 | PF-P3-STOR-104 | Pause timer can oversleep in background (shortcut, no upgrade trigger) | M | `partner_store_providers.dart:109` |

## Tests and tech debt
| # | ID | Issue | Effort | Where |
|---|---|---|---|---|
| 33 | SF-P6-PROF-104 | No tests for dismiss mid-upload, leave mid-save, double tap, real picker limits | M | `test/features/profile/avatar_sheet_test.dart`, `lib/features/profile/providers/profile_providers.dart:17-21` |
| 34 | PF-P2-MENU-102 | `PartnerMenuRepository` has no wire-level test | M | `lib/features/merchant_menu/data/partner_menu_repository.dart:18-72` |
| 35 | PF-P2-MENU-107 | Real add/edit routes have no test (harness builds its own) | S | `test/support/partner_menu_harness.dart:229-233`, `lib/core/router/app_router.dart:163-167` |
| 36 | SF-P6-PROF-114 | Avatar router test proves nothing | S | `test/features/profile/session_refresh_test.dart` |
| 37 | AF-P2-SHOP-003 (app copy) | Store banner tests miss adminHidden-while-active, empty reason, visible | S | `test/features/merchant_store/store_form_test.dart`, `lib/features/merchant_store/store_form.dart:203` |
| 38 | AF-P2-RATE-004 | Dimmed review check asserts only `isNotNull` | S | `test/core/components/sf_review_tile_test.dart:54` |
| 39 | AF-P3-ORDR-004 (app copy) | Student list does not filter refunded rows under scope=active | S | `lib/features/orders/data/orders_repository.dart:36-46` |
| 40 | SF-P3-SRCH-116 | Search cap counts runes in one place, graphemes in another | S | `lib/features/browse/search_notifier.dart:46-49` |
| 41 | SF-P3-CORE-104 | Pixel literals in skeletons and pill | S | `lib/features/browse/home_popular_foods_section.dart:25`, `lib/core/components/sf_status_pill.dart:54,59` |
| 42 | SF-P2-AUTH-105 | `api_client` and session provider import cycle | M | `lib/core/api/api_client.dart`, `lib/features/auth/session_notifier.dart` |
| 43 | PF-P2-MENU-109 | Second widget class (`_LowStockBanner`) in the menu screen file | S | `lib/features/merchant_menu/merchant_menu_screen.dart:207` |
| 44 | PF-P3-STOR-105 | Integration test restore is incomplete | S | `integration_test/partner_store_flow_test.dart:155-158` |
| 45 | SF-P1-CORE-012 | Integration helpers leak a static flag and have no timeouts | S | `integration_test/support/helpers.dart:20-33,143` |
| 46 | SF-P5-ORDR-119 | `advanceOrder` has no timeout | S | `integration_test/support/advance_order.dart:24-33` |
| 47 | SF-P1-CORE-011 | Browse integration test needs a same-day seed (the seeder is backend, the test is app) | S | `integration_test/browse_flow_test.dart:67` |
| 48 | AF-P2-FAQ-005, PF-P4-DASH-103 | Integration tests never run against a seeded backend | M | `integration_test/profile_flow_test.dart`, `partner_menu_flow_test.dart`, `partner_sales_flow_test.dart` |

## Caveat from this run
`app/ios` has no `Podfile` in the repo, so the `PERMISSION_CAMERA` macro that `permission_handler` needs on iOS (named in PF-P1-ORDR-107) is not set. Add it when the Podfile is generated, or the iOS camera permission request will report denied even with the Info.plist key.
