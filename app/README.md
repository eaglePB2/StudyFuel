# Studyfuel app

One Flutter app for every role: students (StudyFuel), merchants (PartnerFuel) and admins (AdminFuel). The role is not chosen in the app; it comes from the signed-in account, and the router sends each role to its own shell (student: Menu / Orders / Cart / Profile; merchant: order queue / menu management). Admins are pointed to the web dashboard. The server enforces every role check; the app only hides screens.

UI is built with `package:material_ui` and a shared design system (`lib/core`). Phase 1 (foundation) is done: theme, tokens, `Sf*` components, router, API client and a Widgetbook catalogue. Feature screens are placeholders until their phase (P2 auth, P3 browse, ...).

## Prerequisites (Windows)

- Flutter 3.50.1 (stable), on `PATH` (`flutter doctor` should be green for Android)
- Android SDK + NDK (Android Studio installs them; typically `C:\Users\<you>\AppData\Local\Android\sdk`)
- An Android emulator (the project is tested on `Pixel_10`) or a USB device
- Backend running for real API calls (`backend/`, Docker Compose)

## Run on the emulator

```
cd app
flutter pub get
flutter run
```

The API base URL defaults to `http://10.0.2.2:8000/api` (10.0.2.2 is the host machine as seen from the Android emulator). The compose ports are bound to loopback only, so a LAN IP does not work. For a physical device, forward the port over USB and point the app at `localhost`:

```
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api
```

Defines are read in `lib/core/config/app_config.dart`:

| Define | Default | Meaning |
|---|---|---|
| `API_BASE_URL` | `http://10.0.2.2:8000/api` | Laravel API base URL |

## Tests and analysis

```
flutter analyze        # must report no issues
flutter test           # all widget, router, API client and theme tests
flutter test test/core/theme/contrast_test.dart   # WCAG contrast of every text/background pair, light and dark
```

`flutter analyze` does not cover `widgetbook/`; run it there too: `cd widgetbook; flutter analyze`.

## Widgetbook (component catalogue, web)

```
cd widgetbook
flutter pub get
flutter run -d chrome
```

Static build and serve:

```
flutter build web --release
cd build/web
python -m http.server 8080     # or any static file server
```

Open `http://localhost:8080/`. Widgetbook 3.x deep-links with a `path` query parameter: the folder, component and use-case names lower-cased with spaces replaced by hyphens, e.g.

```
http://localhost:8080/#/?path=components/sf-button/filled-enabled
```

Folders are `Foundations` and `Components`; component names are the `Sf Button`-style names in `widgetbook/lib/components/`. The toolbar has theme (light/dark), text scale and viewport (phone / tablet) addons.

## Folder conventions

```
lib/core/theme       SfTheme (light/dark ThemeData), SfText, BuildContext helpers
lib/core/tokens      SfPalette (the only place raw hex colours live), SfColors ThemeExtension, spacing, radius, sizes, elevation, order status
lib/core/components  reusable Sf* widgets + components.dart barrel
lib/core/api         Dio client, token store (secure storage), repositories, exceptions
lib/core/router      go_router config, role redirect, route names
lib/core/config      compile-time config (dart-define)
lib/core/demo        demo data for the catalogue and placeholders
lib/features/<name>  one folder per feature (screens, providers, feature-only widgets)
```

- One widget per file, `const` constructors wherever possible.
- Raw hex colours only in `lib/core/tokens/`. Everywhere else read colours from `Theme.of(context).colorScheme` or `context.sf`.
- Features import from `core`; `core` never imports from `features`.

## Lints

`flutter_lints` is the base, with strict language mode (`strict-casts`, `strict-inference`, `strict-raw-types`) and a few extra rules (trailing commas, single quotes, `prefer_final_locals`, `unawaited_futures`, ordered directives). We chose this over `very_good_analysis`: that set is much noisier (e.g. documenting every public symbol) than a student-project foundation needs, while strict mode catches the bugs that matter (implicit `dynamic`). See `analysis_options.yaml`.

## Design rules

- Green is a fill with dark text on it (`onGreen`), never green text on a light background (it fails contrast). Blue is the primary action colour.
- Order status colours come from `OrderStatus` / `SfColors`, always paired with a text label and icon, never colour alone.
- Spacing, radius, sizes and elevation come from tokens, not literals.
- Touch targets are at least 48 x 48 dp (`SfSizes.minTouchTarget`).
- Typography is the Material 3 type scale in Inter (bundled, OFL licence). Prices, times and order codes use tabular figures (`SfText.tabular`).
- Every colour pair used for text must pass 4.5:1 in light and dark; `contrast_test.dart` enforces this.
- Dynamic Color is not used.

## Add a component

1. Create `lib/core/components/sf_<name>.dart`: one public widget, `const` constructor, `super.key`. If it has variants, put the enum in its own file (see `sf_button_variant.dart`).
2. Take colours, spacing, radius and sizes from tokens / theme. No raw hex, no magic numbers, minimum 48 dp for anything tappable, and give icons-only controls a semantic label.
3. Export it from `lib/core/components/components.dart` (keep alphabetical).
4. Add `test/core/components/sf_<name>_test.dart`. Use `renderMatrix('SfName', () => const SfName(...))` from `test/helpers/render_matrix.dart` (renders in light, dark and text scale 1.3 without errors), plus `expectMinTarget` for tappable parts, and tests for behaviour (callbacks, disabled state).
5. Add `widgetbook/lib/components/sf_<name>_component.dart` returning a `WidgetbookComponent` with a use case per state (enabled, disabled, selected, loading, error as relevant), wrapped in `Stage`. Register it in `widgetbook/lib/catalogue.dart`.
6. Contrast: if the component introduces a new foreground/background pair, add it to `test/core/theme/contrast_test.dart`. Check dark mode and at least one 1.3x text scale in Widgetbook.
7. `flutter analyze`, `flutter test`, and `cd widgetbook; flutter analyze`.

## Launcher icon and splash

Sources and regeneration steps are in [assets/branding/README.md](assets/branding/README.md). Config lives at the bottom of `pubspec.yaml` (`flutter_launcher_icons`, `flutter_native_splash`); regenerate with `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.

## Integration test (real backend)

Every `integration_test/*_test.dart` (not `demo/`, which is the footage recorder) runs on an Android emulator against a **dedicated backend stack**: compose project `it1`, started and seeded by the runner. The main `studyfuel` stack is never touched, so its payment driver (Stripe) and data stay yours.

```powershell
& "$env:LOCALAPPDATA/Android/Sdk/emulator/emulator.exe" -avd Pixel_10   # wait until it has booted (emulator-5554)
node tools/integration/run.mjs                    # all files, once
node tools/integration/run.mjs --runs 2           # all files twice, database reset before each pass
node tools/integration/run.mjs orders_flow_test.dart   # chosen files only
```

Needs Docker, Node 22+ and Flutter (`FLUTTER`, `ADB`, `DEVICE` env override the default paths and `emulator-5554`). On a fresh clone the first start installs `backend/vendor` (the one-shot `composer` service); later starts skip it.

What the runner does (`tools/integration/run.mjs`, override `tools/integration/compose.it.yml`):

1. Starts project `it1` (API :8107, Mailpit :8130, database :5447, all on 127.0.0.1) with `PAYMENT_DRIVER=fake` and empty Stripe/PayPal keys on the app **and** the queue worker. No scheduler container runs here; unpaid orders expire by the lazy check. The override is read only by this runner.
2. Preflight: asks the app and queue containers for the resolved payment driver and aborts (exit 2) unless it is `fake`. The checkout tests need the demo card page ("Card payment (demo)"), which exists only on the fake driver.
3. Resets the database (`migrate:fresh --seed`) and seeds what the tests are written against: the `PartnerSalesDemoSeeder` sales history and the `SF-DEMRFD` refunded order. `Kopi O` is hidden by an admin only while `partner_menu_flow_test.dart` runs. Browse and sales data are date-relative (the shop closed "today", sales up to today), which is why each pass starts from a fresh seed; a pass that crosses midnight (Kuala Lumpur) prints a warning, run it again.
4. Clears the cache before each file (login is throttled to 5 a minute per account, and files log in as the same merchant back to back), runs `flutter test integration_test/<file> -d emulator-5554` with `API_BASE_URL=http://10.0.2.2:8107/api` and `MAILPIT_URL=http://10.0.2.2:8130`, and prints a PASS/FAIL table with seconds per file. Exit code 1 if any file failed.

**Time of day:** the checkout tests follow the server clock (Asia/Kuala_Lumpur). The all-day stall counts as closing from 23:29 and there are no pickup slots after about 23:00, so the runner refuses to start (exit 3) between 23:00 and midnight there.

`APP_URL` is not pinned for `it1` and does not need to be: the API builds image and payment URLs from the request host (`10.0.2.2:8107`); see [backend/README.md](../backend/README.md#app_url-and-other-ports).

The stack is left running (a rerun is faster). Stop it with `docker compose -p it1 down`; add `-v` to drop its database volume. `--no-up` skips starting it when it is already up.

## Known limitations

- `SfQrPanel` draws a placeholder pattern. It is not a scannable QR code until the real order QR lands in P5.
- Feature screens are placeholders ("coming in P3", etc.).
- Android is the tested platform. iOS needs Xcode 26 on macOS 15.6+ and has not been built.
