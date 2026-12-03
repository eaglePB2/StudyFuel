import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/features/merchant_store/pause_card.dart';
import 'package:studyfuel/features/merchant_store/pause_chip.dart';

import '../../support/browse_harness.dart' show settle;
import '../../support/partner_menu_harness.dart' show pumpMore, tapKey;
import '../../support/partner_store_harness.dart';

/// The Orders chip and the Store card side by side: one shared provider.
const _both = Scaffold(
  body: Column(
    children: [
      PauseChip(),
      Expanded(child: SingleChildScrollView(child: PauseCard())),
    ],
  ),
);

Future<FakePartnerStoreRepo> _pump(
  WidgetTester t, {
  bool paused = false,
  int? minutes,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
  Widget home = _both,
}) async {
  final clock = FakeClock();
  final repo = FakePartnerStoreRepo(
    storeOf(
      paused: paused,
      pausedUntil: minutes == null ? null : clock.inMinutes(minutes),
    ),
    clock,
  );
  await pumpStore(
    t,
    repo,
    home: home,
    textScale: textScale,
    themeMode: themeMode,
  );
  return repo;
}

Finder get _sheetTitle => find.text('New orders');

void main() {
  group('chip states', () {
    testWidgets('loading shows a neutral "Order status" that does nothing', (
      t,
    ) async {
      final gate = Completer<void>();
      final repo = FakePartnerStoreRepo()..gate = gate.future;
      await pumpStore(t, repo, home: _both);
      final chip = find.byKey(const Key('pause-chip'));
      expect(
        find.descendant(of: chip, matching: find.text('Order status')),
        findsOneWidget,
      );
      await t.tap(chip);
      await pumpMore(t);
      expect(_sheetTitle, findsNothing);
      gate.complete();
      await settle(t);
      expect(
        find.descendant(of: chip, matching: find.text('Taking orders')),
        findsOneWidget,
      );
    });

    testWidgets('failed load: neutral chip, a tap retries', (t) async {
      final repo = FakePartnerStoreRepo()
        ..failWith = const ApiNetworkException();
      await pumpStore(t, repo, home: _both);
      final chip = find.byKey(const Key('pause-chip'));
      expect(find.text('Order status'), findsOneWidget);
      await t.tap(chip);
      await pumpMore(t);
      expect(repo.gets, 2);
      expect(
        find.descendant(of: chip, matching: find.text('Taking orders')),
        findsOneWidget,
      );
    });

    testWidgets('taking orders: success tone, label and semantics', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t);
      final chip = find.byKey(const Key('pause-chip'));
      expect(
        find.descendant(of: chip, matching: find.text('Taking orders')),
        findsOneWidget,
      );
      final pill = t.widget<SfStatusPill>(find.byType(SfStatusPill));
      expect(pill.tone, SfStatusPillTone.positive);
      expect(
        find.bySemanticsLabel('Order status: Taking orders. Tap to change.'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('timed pause: warning tone with the end time', (t) async {
      await _pump(t, paused: true, minutes: 15);
      final chip = find.byKey(const Key('pause-chip'));
      expect(
        find.descendant(
          of: chip,
          matching: find.text('Paused · until 2:15 PM'),
        ),
        findsOneWidget,
      );
      final pill = t.widget<SfStatusPill>(
        find.descendant(of: chip, matching: find.byType(SfStatusPill)),
      );
      expect(pill.tone, SfStatusPillTone.warning);
      expect(pill.icon, Icons.pause_circle);
    });

    testWidgets('paused until reopened: just "Paused"', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, paused: true);
      expect(
        find.descendant(
          of: find.byKey(const Key('pause-chip')),
          matching: find.text('Paused'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Order status: Paused. Tap to change.'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('the chip is a 48 dp target', (t) async {
      await _pump(t);
      final size = t.getSize(find.byKey(const Key('pause-chip')));
      expect(size.height, greaterThanOrEqualTo(SfSizes.minTouchTarget));
    });
  });

  group('sheet', () {
    testWidgets('lists the four durations and no Resume when taking orders', (
      t,
    ) async {
      await _pump(t);
      await t.tap(find.byKey(const Key('pause-chip')));
      await pumpMore(t);
      expect(_sheetTitle, findsOneWidget);
      for (final label in ['15 min', '30 min', '1 hour', 'Until I reopen']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Resume taking orders'), findsNothing);
      for (final key in ['pause-15', 'pause-30', 'pause-60']) {
        expect(
          t.getSize(find.byKey(Key(key))).height,
          greaterThanOrEqualTo(56),
        );
      }
    });

    for (final (key, minutes) in [
      ('pause-15', 15),
      ('pause-30', 30),
      ('pause-60', 60),
      ('pause-until-reopen', null),
    ]) {
      testWidgets('$key: one tap pauses, closes, chip and card update', (
        t,
      ) async {
        final repo = await _pump(t);
        await t.tap(find.byKey(const Key('pause-chip')));
        await pumpMore(t);
        await tapKey(t, key);
        expect(repo.pauses, [minutes]);
        expect(_sheetTitle, findsNothing);
        final expected = switch (minutes) {
          null => 'Paused',
          15 => 'Paused · until 2:15 PM',
          30 => 'Paused · until 2:30 PM',
          _ => 'Paused · until 3:00 PM',
        };
        // Chip and Store card show the same words.
        expect(find.text(expected), findsNWidgets(2));
      });
    }

    testWidgets('paused: Resume first, rows are "Change pause"', (t) async {
      final repo = await _pump(t, paused: true, minutes: 30);
      await t.tap(find.byKey(const Key('pause-chip')));
      await pumpMore(t);
      expect(find.text('Resume taking orders'), findsOneWidget);
      expect(find.text('Change pause'), findsOneWidget);
      await tapKey(t, 'pause-resume');
      expect(repo.resumes, 1);
      expect(_sheetTitle, findsNothing);
      expect(find.text('Taking orders'), findsNWidgets(2));
      expect(find.textContaining('Paused'), findsNothing);
    });

    testWidgets('changing a pause replaces it', (t) async {
      final repo = await _pump(t, paused: true, minutes: 15);
      await t.tap(find.byKey(const Key('pause-chip')));
      await pumpMore(t);
      await tapKey(t, 'pause-60');
      expect(repo.pauses, [60]);
      expect(find.text('Paused · until 3:00 PM'), findsNWidgets(2));
    });

    testWidgets('a failure keeps the sheet open with a banner', (t) async {
      final repo = await _pump(t);
      await t.tap(find.byKey(const Key('pause-chip')));
      await pumpMore(t);
      repo.failWith = const ApiNetworkException();
      await tapKey(t, 'pause-30');
      expect(_sheetTitle, findsOneWidget);
      expect(find.byType(SfInlineBanner), findsOneWidget);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('Taking orders'), findsNWidgets(2));
      // Retry works.
      await tapKey(t, 'pause-30');
      expect(_sheetTitle, findsNothing);
    });

    testWidgets('the Store card opens the same sheet', (t) async {
      await _pump(t);
      await tapKey(t, 'pause-card-button');
      expect(_sheetTitle, findsOneWidget);
    });
  });

  group('store card', () {
    testWidgets('explains the pause and counts down', (t) async {
      final repo = await _pump(t, paused: true, minutes: 15);
      expect(find.text('15 min left'), findsOneWidget);
      expect(
        find.textContaining("Students can't place new orders"),
        findsOneWidget,
      );
      repo.clock.now = repo.clock.now.add(const Duration(minutes: 5));
      await t.pump(const Duration(minutes: 5));
      expect(find.text('10 min left'), findsOneWidget);
    });

    testWidgets('no countdown when taking orders or paused until reopened', (
      t,
    ) async {
      await _pump(t);
      expect(find.byKey(const Key('pause-left')), findsNothing);
      await tapKey(t, 'pause-card-button');
      await tapKey(t, 'pause-until-reopen');
      expect(find.byKey(const Key('pause-left')), findsNothing);
    });
  });

  group('expiry', () {
    testWidgets('refetches once at paused_until, no polling', (t) async {
      final repo = await _pump(t, paused: true, minutes: 15);
      expect(repo.gets, 1);
      expect(find.text('Paused · until 2:15 PM'), findsNWidgets(2));
      // The server has ended the pause by then.
      repo.current = storeOf();
      await repo.clock.elapse(t, const Duration(minutes: 15));
      await settle(t);
      expect(repo.gets, 2);
      expect(find.text('Taking orders'), findsNWidgets(2));
      // And nothing more, however long we wait.
      await repo.clock.elapse(t, const Duration(hours: 2));
      expect(repo.gets, 2);
    });

    testWidgets('flips to taking orders at once, before the refetch answers', (
      t,
    ) async {
      final repo = await _pump(t, paused: true, minutes: 15);
      final gate = Completer<void>();
      repo
        ..current = storeOf()
        ..gate = gate.future;
      await repo.clock.elapse(t, const Duration(minutes: 15));
      expect(repo.gets, 2);
      expect(find.text('Taking orders'), findsNWidgets(2));
      gate.complete();
      await settle(t);
    });

    testWidgets('a pause made now is timed from the answer', (t) async {
      final repo = await _pump(t);
      await tapKey(t, 'pause-card-button');
      await tapKey(t, 'pause-15');
      repo.current = storeOf();
      await repo.clock.elapse(t, const Duration(minutes: 15));
      await settle(t);
      expect(repo.gets, 2);
      expect(find.text('Taking orders'), findsNWidgets(2));
    });

    testWidgets('a server that still says paused does not loop', (t) async {
      final repo = await _pump(t, paused: true, minutes: 15);
      // Same pause comes back: it is already in the past here.
      await repo.clock.elapse(t, const Duration(minutes: 15));
      await settle(t);
      await repo.clock.elapse(t, const Duration(hours: 1));
      expect(repo.gets, 2);
    });
  });

  group('layout', () {
    for (final mode in ThemeMode.values.where((m) => m != ThemeMode.system)) {
      testWidgets('200% text in $mode: chip, card and sheet fit', (t) async {
        await _pump(
          t,
          paused: true,
          minutes: 15,
          textScale: 2,
          themeMode: mode,
        );
        expect(t.takeException(), isNull);
        await t.tap(find.byKey(const Key('pause-chip')));
        await pumpMore(t);
        expect(t.takeException(), isNull);
        expect(_sheetTitle, findsOneWidget);
      });
    }
  });
}
