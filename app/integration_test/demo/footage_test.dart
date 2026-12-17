// Demo-footage drivers S01-S14 (docs/demo/footage.md). Not a regression test:
// each shot is a testWidgets named after its id, run one at a time by
// tools/demo-footage/record.mjs, which resets the database to the shot's start
// state first (`studyfuel:demo-footage <state>`) and records the screen
// between the `@@REC` markers. Needs the rec1 stack with PAYMENT_DRIVER=fake.
import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/merchant_menu/menu_food_row.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/merchant_orders/scanner/camera_access.dart';
import 'package:studyfuel/features/merchant_orders/scanner/scanner_view.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store_repository.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import '../support/advance_order.dart';
import '../support/demo_order.dart';
import '../support/fake_paypal_page.dart';
import '../support/helpers.dart';
import 'demo_support.dart';

const stall = 'Banyan Bites';

Finder _merchantCard(String name) =>
    find.byWidgetPredicate((w) => w is SfMerchantCard && w.name == name);

Finder _byKey(String key) => find.byKey(Key(key));

Finder _input(String key) =>
    find.descendant(of: _byKey(key), matching: find.byType(TextField));

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _orderCard(String code) => find.byWidgetPredicate(
  (w) => w is SfOrderCard && w.orderCode.endsWith(code),
);

/// A time label of the pickup slot wheel (a label like 12:30, not "Full").
Finder _timeChip() => find.descendant(
  of: find.byType(SfSlotWheel),
  matching: find.byWidgetPredicate(
    (w) => w is Text && RegExp(r'^\d{2}:\d{2}$').hasMatch(w.data ?? ''),
  ),
);

Finder _foodRow() => find.byWidgetPredicate(
  (w) => w is MenuFoodRow,
);

// ---- student pre-roll -------------------------------------------------------

Future<void> _studentHome(WidgetTester tester) async {
  await bootApp(
    tester,
    overrides: [
      paymentWebViewBuilderProvider.overrideWithValue(
        (spec) => FakePayPalPage(spec: spec),
      ),
    ],
  );
  await logIn(tester, studentEmail);
  await waitFor(tester, find.byType(StudentShell));
  await waitFor(tester, _merchantCard(stall));
}

Future<void> _openStall(WidgetTester tester) async {
  await tapOn(tester, _merchantCard(stall));
  await waitFor(tester, find.text('Opening hours'));
  // The food list loads after the page and sits below the hours table: scroll until it shows.
  final page = find
      .ancestor(of: find.text('Opening hours'), matching: find.byType(Scrollable))
      .first;
  final end = DateTime.now().add(const Duration(seconds: 40));
  while (find.byType(SfFoodCard).evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) throw StateError('no food cards on the stall page');
    final retry = find.text('Try again');
    if (retry.hitTestable().evaluate().isNotEmpty) await tester.tap(retry.hitTestable().first);
    await tester.drag(page, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await waitFor(tester, find.byType(SfFoodCard));
}

/// Adds the [index]th food of the open stall page to the cart.
Future<void> _addFood(WidgetTester tester, int index) async {
  await tapOn(tester, find.byType(SfFoodCard).at(index));
  await waitFor(tester, find.textContaining('Add to cart'));
  await tapOn(tester, find.textContaining('Add to cart'));
  await waitFor(tester, find.text('Added to cart'));
}

/// Cart tab with [count] different foods in it, student tab bar visible. One visit to the stall:
/// add a food, go back to the stall page, add the next.
Future<void> _cartWith(WidgetTester tester, int count) async {
  await _openStall(tester);
  for (var i = 0; i < count; i++) {
    await _addFood(tester, i);
    if (i < count - 1) {
      await tapOn(tester, find.byType(BackButton));
      await waitFor(tester, find.byType(SfFoodCard));
    }
  }
  await tapOn(tester, find.text('View cart'));
  await waitFor(tester, find.text('Subtotal'));
}

Future<void> _openOrder(WidgetTester tester, {bool history = false}) async {
  await tapOn(tester, _tab('Orders'));
  if (history) {
    await waitFor(tester, find.text('History'));
    await tapOn(tester, find.text('History'));
  }
  await waitFor(tester, _orderCard(orderCode));
  await tapOn(tester, _orderCard(orderCode));
  await waitFor(tester, find.text('#$orderCode'));
}

/// Types [text] one character at a time, like a person.
Future<void> _typeSlowly(WidgetTester tester, Finder field, String text) async {
  final f = await pumpUntilHittable(tester, field);
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 300));
  for (var i = 1; i <= text.length; i++) {
    await tester.enterText(f, text.substring(0, i));
    await tester.pump(const Duration(milliseconds: 45));
  }
}

// ---- partner pre-roll -------------------------------------------------------

Future<void> _partnerHome(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await bootApp(tester, overrides: overrides);
  await logIn(tester, partnerEmail);
  await waitFor(tester, find.byType(MerchantShell));
  await tester.pump(const Duration(seconds: 2));
}

/// A stand-in for the camera, which the emulator has none of: a dark
/// viewfinder with the order's pickup QR in it that "sees" the code after
/// [seeAfter] and gives the app the raw text a real scan would.
class _FakeCameraFeed extends StatefulWidget {
  const _FakeCameraFeed({required this.onCode, required this.seeAfter});

  final ValueChanged<String> onCode;
  final Duration seeAfter;

  @override
  State<_FakeCameraFeed> createState() => _FakeCameraFeedState();
}

class _FakeCameraFeedState extends State<_FakeCameraFeed> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      widget.seeAfter,
      () => widget.onCode('studyfuel:pickup:$orderToken'),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B2330), Color(0xFF2B3442)],
      ),
    ),
    child: Center(
      child: Padding(
        padding: EdgeInsets.all(48),
        child: SfQrPanel(data: 'studyfuel:pickup:$orderToken', maxSize: 240),
      ),
    ),
  );
}

class _GrantedCamera implements CameraAccess {
  const _GrantedCamera();

  @override
  Future<CameraStatus> status() async => CameraStatus.granted;

  @override
  Future<CameraStatus> request() async => CameraStatus.granted;

  @override
  Future<void> openSettings() async {}
}

void main() {
  // ---- Student ---------------------------------------------------------------

  testWidgets('S01 student browses stalls', (tester) async {
    await _studentHome(tester);
    await recorded(tester, () async {
      await slowDrag(tester, find.byType(Scrollable).first, const Offset(0, -380));
      await hold(tester, 0.4);
      await tapOn(tester, _merchantCard(stall));
      await waitFor(tester, find.text('Opening hours'));
      await hold(tester, 1.6);
    });
  });

  testWidgets('S02 student adds food to the cart', (tester) async {
    await _studentHome(tester);
    await _openStall(tester);
    await recorded(tester, () async {
      await hold(tester, 0.5);
      await tapOn(tester, find.byType(SfFoodCard).first);
      await waitFor(tester, find.textContaining('Add to cart'));
      await hold(tester, 1.2);
      await tapOn(tester, find.textContaining('Add to cart'));
      await waitFor(tester, find.text('Added to cart'));
      await hold(tester, 1.4);
    });
  });

  testWidgets('S03 student picks a pickup time', (tester) async {
    await _studentHome(tester);
    await _cartWith(tester, 3);
    await recorded(tester, () async {
      await hold(tester, 1.0);
      await tapOn(tester, find.text('Checkout'));
      await waitFor(tester, find.text('Invoice summary'));
      await hold(tester, 0.6);
      await tapOn(tester, find.text('Pick a time'));
      await waitFor(tester, find.textContaining('Pickup at '));
      await hold(tester, 0.9);
      await tapOn(tester, _timeChip().at(1));
      await waitFor(tester, find.textContaining('Pickup at '));
      await hold(tester, 0.8);
    });
  });

  testWidgets('S04 student pays', (tester) async {
    await _studentHome(tester);
    await _cartWith(tester, 1);
    await tapOn(tester, find.text('Checkout'));
    await waitFor(tester, find.text('Invoice summary'));
    await tapOn(tester, find.text('Pick a time'));
    await waitFor(tester, find.textContaining('Pickup at '));
    await tapOn(tester, _timeChip().at(1));
    await waitFor(tester, find.textContaining('Pickup at '));
    await recorded(tester, () async {
      await hold(tester, 1.5);
      await tapOn(tester, find.textContaining('Pay ·'));
      await waitFor(tester, find.text('Approve on fake PayPal'));
      await hold(tester, 2.2);
      await tapOn(tester, find.text('Approve on fake PayPal'));
      await waitFor(tester, find.text('Payment successful'));
      await hold(tester, 3.0);
    });
  });

  testWidgets('S05 student tracks the order', (tester) async {
    await _studentHome(tester);
    await _openOrder(tester);
    final detail = orderDetailProvider(int.parse(orderId)).notifier;
    await recorded(tester, () async {
      await hold(tester, 1.2);
      await advanceOrder(orderCode, 'preparing');
      await containerOf(tester).read(detail).refresh();
      await hold(tester, 2.2);
      await advanceOrder(orderCode, 'ready');
      await containerOf(tester).read(detail).refresh();
      await hold(tester, 2.4);
    });
  });

  testWidgets('S06 student shows the pickup QR', (tester) async {
    await _studentHome(tester);
    await _openOrder(tester);
    await recorded(tester, () async {
      await hold(tester, 1.0);
      await tester.ensureVisible(find.byType(SfQrPanel));
      await hold(tester, 3.0);
    });
  });

  testWidgets('S07 student rates the order', (tester) async {
    await _studentHome(tester);
    await _openOrder(tester, history: true);
    await waitFor(tester, find.text('Save rating'));
    final stars = find
        .descendant(
          of: find.byType(SfRatingInput),
          matching: find.byType(InkResponse),
        )
        .first;
    await recorded(tester, () async {
      await hold(tester, 0.6);
      await tapOn(tester, find.descendant(
        of: find.byType(SfRatingInput).first,
        matching: find.byType(InkResponse),
      ).at(4));
      await hold(tester, 0.4);
      await _typeSlowly(
        tester,
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is SfTextField && w.label.startsWith('Comment for'),
          ).first,
          matching: find.byType(TextField),
        ),
        'Hot and crispy, ready right on time.',
      );
      await tapOn(tester, find.text('Save rating').first);
      await waitFor(tester, find.text('Edit'));
      await hold(tester, 0.8);
    });
    expect(stars, findsWidgets);
  });

  // ---- Partner ---------------------------------------------------------------

  testWidgets('S08 partner sees a new order alert', (tester) async {
    await _partnerHome(tester);
    await recorded(tester, () async {
      await hold(tester, 1.0);
      await createDemoOrder(merchantEmail: partnerEmail);
      await containerOf(tester)
          .read(partnerOrdersProvider(OrdersScope.active).notifier)
          .poll();
      await waitFor(tester, find.textContaining('New order'));
      await hold(tester, 2.4);
    });
  });

  testWidgets('S09 partner starts preparing', (tester) async {
    await _partnerHome(tester);
    await waitFor(tester, find.text('Start preparing'));
    await recorded(tester, () async {
      await hold(tester, 1.4);
      await tapOn(tester, find.text('Start preparing').first);
      await waitFor(tester, find.text('Mark ready'));
      await hold(tester, 2.0);
    });
  });

  testWidgets('S10 partner marks ready', (tester) async {
    await _partnerHome(tester);
    await waitFor(tester, find.text('Mark ready'));
    await recorded(tester, () async {
      await hold(tester, 1.4);
      await tapOn(tester, find.text('Mark ready').first);
      await waitFor(tester, find.text('Hand over'));
      await hold(tester, 2.0);
    });
  });

  testWidgets('S11 partner scans the QR and hands over', (tester) async {
    await _partnerHome(
      tester,
      overrides: [
        cameraAccessProvider.overrideWithValue(const _GrantedCamera()),
        scannerViewBuilderProvider.overrideWithValue(
          (context, onCode) => _FakeCameraFeed(
            onCode: onCode,
            seeAfter: const Duration(milliseconds: 3200),
          ),
        ),
      ],
    );
    await waitFor(tester, find.text('Hand over'));
    await recorded(tester, () async {
      await hold(tester, 0.8);
      await tapOn(tester, find.widgetWithText(SfButton, 'Scan'));
      await waitFor(tester, find.text('Scan pickup code'));
      await waitFor(tester, find.text('Handed over'));
      await hold(tester, 3.0);
    });
  });

  testWidgets('S12 partner manages the menu', (tester) async {
    await _partnerHome(tester);
    await tapOn(tester, _tab('Menu'));
    await waitFor(tester, _foodRow());
    await recorded(tester, () async {
      await hold(tester, 0.8);
      await tapOn(tester, _foodRow().at(1));
      await waitFor(tester, _byKey('food-save'));
      await hold(tester, 0.6);
      await _typeSlowly(tester, _input('food-price'), '9.50');
      await tapOn(tester, _byKey('food-save'));
      await waitFor(tester, find.text('RM 9.50'));
      await tapOn(
        tester,
        find.descendant(of: _foodRow().at(1), matching: find.byType(Switch)),
      );
      await waitFor(tester, find.text('Off menu'));
      await hold(tester, 0.8);
    });
  });

  testWidgets('S13 partner pauses the stall', (tester) async {
    await _partnerHome(tester);
    final repo = containerOf(tester).read(partnerStoreRepositoryProvider);
    try {
      await tapOn(tester, _tab('Store'));
      await waitFor(tester, _byKey('pause-card-button'));
      await recorded(tester, () async {
        await hold(tester, 1.2);
        await tapOn(tester, _byKey('pause-card-button'));
        await waitFor(tester, find.text('New orders'));
        await hold(tester, 1.0);
        await tapOn(tester, _byKey('pause-15'));
        await waitFor(tester, find.textContaining('Paused · until'));
        await hold(tester, 1.2);
      });
    } finally {
      await repo.resume();
    }
  });

  testWidgets('S14 partner reads the sales dashboard', (tester) async {
    await _partnerHome(tester);
    await tapOn(tester, _tab('Sales'));
    await waitFor(tester, find.byType(SfRangeControl));
    await recorded(tester, () async {
      await hold(tester, 0.8);
      await tapOn(
        tester,
        find.descendant(
          of: find.byType(SfRangeControl),
          matching: find.text('7 days'),
        ),
      );
      await waitFor(tester, find.text('Revenue by day'));
      await hold(tester, 1.2);
      await slowDrag(tester, find.byType(Scrollable).first, const Offset(0, -420), seconds: 1.8);
      await hold(tester, 1.0);
    });
  });
}
