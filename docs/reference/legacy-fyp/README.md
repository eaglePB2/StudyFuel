# Original FYP reference (2023-24)

Figures extracted from `docs/Documentation of the Studyfuel and Partnerfuel.doc` (the original FYP documentation, kept locally and not committed). They are a record of **what the old system did and showed**, not a design to copy. The visual direction for the rebuild is in `PRODUCT.md` and `CLAUDE.md`, and the old database design is deliberately not reused (see "Known flaws" below).

The images are low resolution (screens are 302×621). Real stall names in the screenshots are from the original deployment; never reuse them as demo data.

## Diagrams (`diagrams/`)
| File | Figure |
|---|---|
| `context-diagram.gif` | 3.3-1 Whole-system context diagram |
| `dfd-admin.gif`, `dfd-member.gif`, `dfd-partner.gif` | 3.3-2 to 3.3-4 Data flow diagrams |
| `erd.gif` | 3.4-1 ERD |
| `data-dictionary-1..4.gif` | 3.5-1 Data dictionary |

## Student app (`studyfuel/`), figures 4.1-1 to 4.1-15
| File | Screen |
|---|---|
| `01-splash` | Splash / "Get Started" after login |
| `02-menu` | Home: logo header, search, banner, "Our partners" carousel, "Popular foods" (top 5 by rating), bottom nav Home / Orders / Cart / Settings |
| `03-profile`, `04-edit-profile`, `05-renew-password` | Profile: edit name and phone, change password, FAQ, logout |
| `06-search` | All foods by default; keyword search plus multi-select popular tags |
| `07-partner-details` | Partner name, tags, hours, open days, contact, featured foods |
| `08-food-details` | Image, name, partner, rating, description, quantity, "Add to cart" |
| `09-cart-empty`, `10-cart-filled` | Cart; Pay Now disabled when empty |
| `11-checkout-dark` | Pickup address, estimated pickup time, invoice, PayPal (dark theme) |
| `12-orders` | Current / History tabs; PAYID, date, quantity, total, status (30-minute countdown, then the food status) |
| `13-qr-scan` | Camera to scan the partner's QR code to complete the order |
| `14-order-details` | Order items and status |
| `15-rating` | Rate each received item 1–5 stars, once |

## Partner app (`partnerfuel/`), figures 4.2-1 to 4.2-10
| File | Screen |
|---|---|
| `01-dashboard` | Earnings banner, monthly sales (last 3 months / year), popular sales share, rating counts |
| `02-settings` | Profile image (pencil), edit account, change password, logout |
| `03-image-crop` | Forced square crop with rotate/scale |
| `04-profile` | Owner, phone, shop name, email, address, tags, business time, rest time, open days |
| `05-time-picker` | Business / rest time pickers (Android picker) |
| `06-open-days` | Weekday checkboxes |
| `07-foods-crud` | Food list: + to add, tap to edit, switch to enable/disable, swipe left to delete |
| `08-edit-food` | Name, tags, description, quantity, price, image; submit only when valid |
| `09-orders` | Current (to prepare) / Pending (ready, awaiting pickup) / History (collected) |
| `10-qr-code` | The stall's static QR code to save or print |

## Known flaws of the old design (don't repeat)
- Members, partners and admins were separate tables with separate logins. The rebuild uses one `users` table with a role.
- Auth trusted a Firebase uid sent in the request body. The rebuild uses Sanctum tokens.
- Open days were seven boolean columns. Use one row per weekday instead.
- One order could span several partners, with a status on every item. Split checkout into one order per partner (decision for P4).
- The PayPal secret and the order total lived in the app. Both belong on the server.
