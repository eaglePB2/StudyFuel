# Original FYP reference (2023-24)

Figures extracted from `docs/Documentation of all report.doc`, the complete original FYP report. It is kept locally and not committed; it supersedes the shorter `Documentation of the Studyfuel and Partnerfuel.doc`. The figures record **what the old system did and showed**, not a design to copy. The rebuild's visual direction is in `PRODUCT.md` and `CLAUDE.md`, and the old database design is deliberately not reused (see "Known flaws" below).

Images are low resolution (phone screens are 302×621). Real stall names in the screenshots come from the original deployment; never reuse them as demo data. Admin figures with several pictures carry suffixes (`-a`, `-b`, ...). The mapping was matched by eye.

## Diagrams (`diagrams/`)
| File | Figure |
|---|---|
| `context-diagram` | Whole-system context diagram |
| `dfd-admin`, `dfd-member`, `dfd-partner` | Data flow diagrams |
| `erd` | ERD |
| `data-dictionary-1..4` | Data dictionary |

## Student app (`studyfuel/`), figures 4.1-1 to 4.1-18
| File | Screen |
|---|---|
| `01-login` | Email + password, forgot password, register link, Google sign-in |
| `02-register` | Email, password, confirm password, mobile number; live validation, button enabled only when valid |
| `03-forgot-password` | Enter email, receive a reset link |
| `04-splash` | "Get Started" after login |
| `05-menu` | Home: logo header, search, banner, "Our partners" carousel, "Popular foods" (top 5 by rating), bottom nav Home / Orders / Cart / Settings |
| `06-profile`, `07-edit-profile`, `08-renew-password` | Edit name and phone, change password (old password checked), FAQ, logout |
| `09-search` | All foods by default; keyword search plus multi-select popular tags |
| `10-partner-details` | Partner name, tags, hours, open days, contact, featured foods |
| `11-food-details` | Image, name, partner, rating, description, quantity, "Add to cart" |
| `12-cart-empty`, `13-cart-filled` | Cart; Pay Now disabled when empty |
| `14-checkout-dark` | Pickup address, estimated pickup time, invoice, PayPal (dark theme) |
| `15-orders` | Current / History; PAYID, date, quantity, total, status (30-minute countdown, then the food status) |
| `16-qr-scan` | Scan the partner's QR code to complete the order |
| `17-order-details` | Order items and status |
| `18-rating` | Rate each received item 1–5 stars, once |

## Partner app (`partnerfuel/`), figures 4.2-1 to 4.2-11
| File | Screen |
|---|---|
| `01-login` | Login only; **no self-registration**, because partners are onboarded by the university and an admin creates the account |
| `02-dashboard` | Earnings banner, monthly sales (last 3 months / year), popular sales share, rating counts |
| `03-settings` | Profile image, edit account, change password, logout |
| `04-image-crop` | Forced square crop with rotate/scale |
| `05-profile` | Owner, phone, shop name, email, address, tags, business time, rest time, open days |
| `06-time-picker` | Business / rest time pickers |
| `07-open-days` | Weekday checkboxes |
| `08-foods-crud` | + to add, tap to edit, switch to enable/disable, swipe left to delete |
| `09-edit-food` | Name, tags, description, quantity, price, image; submit only when valid |
| `10-orders` | Current (to prepare) / Pending (ready, awaiting pickup) / History (collected) |
| `11-qr-code` | The stall's static QR code to save or print |

## Admin website (`adminfuel/`), figures 4.3-1 to 4.3-21
A web dashboard (Laravel Blade) with a collapsible side drawer, a light/dark toggle and a profile menu.

| File | Screen |
|---|---|
| `01-login` | Email + password, remember me |
| `02-main-light`, `02-main-dark` | Shell: side drawer (Dashboard, Admins, Members, Partners, Orders, Products), theme toggle |
| `03-profile-a/b/c` | Profile overview, edit name/phone/image, change password |
| `04-dashboard-*` | Totals (products, revenue, orders, members); weekly / monthly / yearly sales charts |
| `05-admins` | **Super Admin only**: admin list with view / edit / deactivate / reset password |
| `06-create-admin*` | Name, phone, email; new admins get a default password and must change it |
| `07-view-admin`, `08-edit-admin` | Admin details / edit |
| `09-*` | Deactivate admin (confirm), deactivated list with restore |
| `10-*` | Reset admin password (confirm, success) |
| `11-members*` | Member list; admins deactivate, **only Super Admin restores** |
| `12-partners` | Partner list with create / view / edit / deactivate / reset password |
| `13-create-partner-a/b` | Partner name, email, owner phone, tags, shop name/email/phone, address; hours and days left to the partner |
| `14-view-partner`, `15-edit-partner-a/b` | Partner details / edit |
| `16-*` | Deactivate partner, deactivated list; **only Super Admin restores** |
| `17-orders`, `18-view-order` | Orders (id, member, amount, total, payment type, status) and detail with member and payment id |
| `19-products`, `20-view-product` | Products (image, name, shop, tags, price, status) and detail with the partner's info |
| `21-*` | Deactivate product, deactivated list, restore (**Super Admin only**) |

The report's Part V has full test tables: StudyFuel 12 cases, PartnerFuel 11, AdminFuel 31. They're a good source of acceptance criteria per phase.

## Known flaws of the old design (don't repeat)
- Members, partners and admins were separate tables with separate logins. The rebuild uses one `users` table with a role.
- Auth trusted a Firebase uid sent in the request body. The rebuild uses Sanctum tokens.
- Open days were seven boolean columns. Use one row per weekday instead.
- One order could span several partners, with a status on every item. Split checkout into one order per partner (decision for P4).
- The PayPal secret and the order total lived in the app. Both belong on the server.
- New admins got a shared default password. The rebuild sends a set-password link by email instead (Mailpit locally).
