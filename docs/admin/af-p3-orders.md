# AdminFuel P3 Orders: spec v1

This is the spec for phase AF-P3 Orders. It adds three things to the `/admin` panel:
- order search and detail;
- full refunds through the payment gateway (PayPal or Stripe, whichever `PAYMENT_DRIVER` selects);
- an orders CSV.

It also adds a new order status, `refunded`, which the student and partner app tabs show.

Phase and module tables are in `CLAUDE.md` (AdminFuel). The panel rules (access, policies, audit log, CSV, look) carry over from `docs/admin/af-p1-accounts.md` and `docs/admin/af-p2-catalogue.md`. API conventions are in `docs/api/auth-v1.md`.

The legacy admin orders area was view-only: a list sorted and filtered in the browser, a detail page, and empty stub actions. AF-P3 covers that and adds the refund.

## Decisions (agreed 2026-12-09)
- **Full refunds only.** No partial refunds.
- **Which orders:** any order that was paid, whatever its status now: `paid`, `preparing`, `ready` or `collected`. A refund after pickup covers cases like "the food was bad".
- **Who:** any admin. Super admin is not required. The admin must give a reason (5–300 characters) and confirm. Every refund is audited.
- **Restock:** only when the order is still `paid`, meaning the stall hasn't started it. From `preparing` onwards the food has been made, so stock stays as it is.
- **Student notice:** the student always gets an email with the order code, shop, amount and reason. The app shows the order as **Refunded**, with the reason. The stall also sees it as Refunded in its history.
- `refunded` is a final status. Nothing can move an order out of it.

## Data model
| Table | Change |
|---|---|
| `orders` | Add `refunded` to the status enum. Rebuild `orders_status_check` the same way `replaceStatusCheck()` does in the `2026_12_01` migration. The pickup-token check treats `refunded` as a status that may keep its token, because the token was issued at payment. Add `refunded_at` (timestamp, nullable) and `refund_reason` (string 300, nullable). |
| `payments` | Add `capture_id` (string, nullable, indexed). Backfill it from `payload->purchase_units[0].payments.captures[0].id` for existing captured PayPal payments; fake payments get a fake id. Capture now writes this column. Add `refund_id` (string, nullable), `refunded_at` (timestamp, nullable) and `refund_status` (string, nullable: the provider's status, e.g. `COMPLETED` or `PENDING`). Add `refunded` to the payment `status` values. |

- `OrderStatus` enum (`app/Enums/OrderStatus.php`): add `Refunded`, plus `isRefundable()`, which is true for `paid`, `preparing`, `ready` and `collected`.
- `canAdvanceTo()` already refuses moves outside the paid → collected chain, so a stall can never advance a refunded order. Add a test anyway.
- **Handover must refuse a refunded order:** both QR scan and typed code get the same error as an unknown or invalid code. Don't add a new error code that would reveal the order exists.

## Payment gateway
- `PaymentGateway` gains `refund(Payment $payment, string $reason): RefundResult`, where `RefundResult` holds `ok`, `refundId`, `providerStatus` and `error`.
- **PayPalGateway:**
  - `POST /v2/payments/captures/{capture_id}/refund` with an empty amount, which means a full refund.
  - The `PayPal-Request-Id` header is `refund-{order code}`, so a retry can never refund twice.
  - `note_to_payer` is the reason, cut to PayPal's limit.
  - `COMPLETED` and `PENDING` both count as success, and the provider status is stored. Anything else is a failure: an error status, an HTTP error or a timeout.
  - Errors never include the secret, the token or the raw response in what the admin sees. Log the details server-side without credentials.
- **FakeGateway:** succeeds by default and records its calls the way `$captureCalls` does. Tests can make it fail with a static switch, and the e2e run can make it fail with the order code. Inference, to confirm in code: a dev-only order code or flag is the simplest trigger. It must work only in local/testing, like AF-P2's demo hook.
- No webhooks in this phase. A `PENDING` refund stays recorded as refunded, with `refund_status = PENDING`.

## Refund service (one place, e.g. `App\Services\Admin\Refunds::refund(Order, string $reason)`)
1. Open a transaction and lock the order row (`lockForUpdate`, the same pattern as `advanceLocked`).
2. Check that `status->isRefundable()` holds and that the payment is `captured` with a `capture_id`. If not, throw a domain error: "This order can't be refunded".
3. Call `gateway->refund()` while holding the lock.
   - Admin refunds are rare, and holding the lock stops a stall from advancing or handing over the order mid-refund.
   - The idempotency key makes retries safe.
4. **On failure:** change nothing, write no audit entry and send no mail. The one exception is a provider answer `charge_already_refunded` (staff refunded it by hand at the provider): the order and payment are recorded as refunded with no refund id, the normal `order.refunded` audit entry is written (with `already_refunded_at_provider`), stock is restocked as usual and the student is mailed. The admin sees "The payment provider could not refund this order. Nothing was changed. Try again later."
5. **On success**, in the same transaction:
   - set the order to `refunded`, with `refunded_at` and `refund_reason`;
   - set the payment's refund fields;
   - restock, but only if the previous status was `paid`: add each item's quantity back to its food, including soft-deleted foods (`withTrashed`, as capture does);
   - write the audit entry `order.refunded`, with the code, amount, previous status and whether stock was restocked;
   - queue the student notification `afterCommit`.

## Panel screens
Navigation group **Sales**, screen **Orders**. All admins can use it.

### Orders table
- **Columns:** code, student (`reviewerName()`-style display name, linked to the AF-P1 student), shop (linked to the AF-P2 shop), total (RM from sen), status badge, paid at, created.
- **Search:** code, student name, student email, shop name.
- **Filters:**
  - status, multi-select. The default is "Paid and later" (`paid`, `preparing`, `ready`, `collected`, `refunded`), so abandoned checkouts stay hidden unless the admin asks for them;
  - shop;
  - paid-at date range, using `config('studyfuel.timezone')`.
- Sorted newest first by default, paginated on the server.
- Eager-load the student, merchant and payment, so there are no N+1 queries.

### Order view
- **Header:** code, status, total, and the student and shop links.
- **Items:** name, unit price, quantity, line total, and the order total.
- **Timeline:** created, paid, preparing, ready, collected and refunded, each with its time in the campus timezone. Steps that didn't happen show nothing; no placeholder dashes (CORE-013 rule).
- **Payment:** driver, provider order id, capture id, amount, captured at. If refunded, also refund id, refund status, refunded at and reason.
- **Action "Refund…":** only visible when the order is refundable.
  - The modal shows the amount, the student and whether stock will be put back ("Stock will be put back: the stall hasn't started this order" or "Stock stays as is: the stall has already prepared this order").
  - It has a required reason field and a confirm button labelled "Refund RM x.xx".

### CSV export
- Exports the current filtered rows with these columns: code, created, paid at, status, shop, student name, student email, total (RM), refunded at, refund reason.
- Uses the AF-P1 `Csv` helper (BOM, injection escaping, phone rule).

## Student notification
- A queued notification, `OrderRefunded`, mailed to the student with:
  - subject "Your StudyFuel order {code} was refunded";
  - shop name, amount, reason;
  - "Refunds usually reach your original payment method within a few days";
  - "Contact the StudyFuel team if you have questions".
- It never includes the admin's name or email. It is sent whatever the student's account state is, because the money is theirs either way.

## API changes
Both sides build against this section. The backend session also updates the existing contract docs it touches: student orders, partner orders and partner dashboard.

- **Status string:** `refunded` can now appear wherever an order status appears.
- **Student `OrderResource` and `OrderSummaryResource`:**
  - `status: "refunded"`;
  - a new `refund: null | { "at": ISO, "reason": "…" }`;
  - no `pickup_token` when refunded;
  - `can_rate: false` when refunded.
  - An existing rating stays.
- **Partner orders:** the history list includes refunded orders, with `status: "refunded"` and `refunded_at`. The active queue never shows them.
- **Partner dashboard (PF-P4):** a refunded order counts in neither today's orders nor revenue nor top foods. Check the current queries; if they count by `paid_at`, add a status filter. Add a test.

## App changes
- `app/lib/core/tokens/order_status.dart`: add `refunded`. Student and merchant code share this file.
- **Student:**
  - In the orders list, a refunded order sits in History with a **Refunded** badge (text plus icon, not colour alone).
  - The order detail shows a notice at the top: "Refunded on {date}: {reason}". There is no QR and no rate button.
- **Partner:** in the history list, a refunded order shows the Refunded badge.
- Use the design system's tokens and existing `Sf*` widgets, and add a Widgetbook use case for any new widget or badge variant.

## Tests
- **Pest:**
  - Refund each refundable status, one test each.
  - Refuse `pending_payment`, `failed`, `expired`, `cancelled` and `refunded`.
  - Restock only from `paid`, including a soft-deleted food.
  - A gateway failure changes nothing: no status change, no audit entry, no mail.
  - Idempotency header is `refund-{code}`.
  - PayPal request shape (`Http::fake`), with COMPLETED and PENDING handled.
  - Capture fills `capture_id`, and the backfill migration works.
  - A stall can't advance a refunded order.
  - Handover refuses a refunded order with the generic error.
  - Student and partner resources have the right fields.
  - The partner dashboard excludes refunded orders.
  - Mail is queued after commit, with no admin identity in it.
  - Audit entry is written.
  - The Orders screen: search, filters and the "Paid and later" default.
  - CSV columns and escaping.
  - Only admins can reach Orders.
- **Flutter:**
  - Widget tests: Refunded badge, student notice, no QR or rate button when refunded, partner history badge.
  - Integration test on the emulator: a refunded order shows correctly in student History. The seed or a dev route sets it up.
- **Playwright** (`e2e-tester`, after QA PASS):
  - search an order by code;
  - refund it with a reason, then see status Refunded, the audit entry and the student email in Mailpit;
  - a fake-failure refund leaves the order unchanged and shows the error;
  - export the CSV;
  - run strict axe on Orders (list, view, refund modal) in light and dark mode.

## Out of scope for AF-P3
- Partial refunds.
- PayPal webhooks.
- Disputes and chargebacks.
- Refunds started by the stall or the student.
- Cancelling an unpaid order from the panel.
- Dashboard figures (P4).

## AF-P5 note: pickup slots
- Orders table: `Pickup` column (campus time `d M H:i`, `ASAP` when `pickup_at` is null), sortable. Ascending puts ASAP last (Postgres default), descending puts it first.
- Order detail, Order section: `Pickup` entry, same text.
- CSV: `Pickup at` right after `Paid at` (`Y-m-d H:i` campus time, empty for ASAP).
