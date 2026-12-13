import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_store/store_validators.dart';

import '../../support/partner_menu_harness.dart' show pumpMore, tapKey, typeKey;
import '../../support/partner_store_harness.dart';

Future<FakePartnerStoreRepo> _pump(
  WidgetTester t, {
  FakePartnerStoreRepo? repo,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final r = repo ?? FakePartnerStoreRepo();
  await pumpStore(t, r, textScale: textScale, themeMode: themeMode);
  return r;
}

SfButton _save(WidgetTester t) =>
    t.widget<SfButton>(find.byKey(const Key('store-save')));

Future<void> _tapSave(WidgetTester t) async {
  await t.tap(find.byKey(const Key('store-save')));
  await pumpMore(t);
}

void main() {
  group('rules', () {
    test('name 2 to 80 after trimming', () {
      expect(StoreValidators.name(' A '), isNotNull);
      expect(StoreValidators.name('Ab'), isNull);
      expect(StoreValidators.name('x' * 80), isNull);
      expect(StoreValidators.name('x' * 81), isNotNull);
    });

    test('description at most 500, address at most 200', () {
      expect(StoreValidators.description('x' * 500), isNull);
      expect(StoreValidators.description('x' * 501), isNotNull);
      expect(StoreValidators.address('x' * 200), isNull);
      expect(StoreValidators.address('x' * 201), isNotNull);
    });

    test('phone: empty ok, digits spaces dash, leading plus, 7 to 20', () {
      expect(StoreValidators.phone('  '), isNull);
      expect(StoreValidators.phone('03-1234 5678'), isNull);
      expect(StoreValidators.phone('+60 3-1234 5678'), isNull);
      expect(StoreValidators.phone('1234567'), isNull);
      expect(StoreValidators.phone('123456'), isNotNull);
      expect(StoreValidators.phone('1' * 21), isNotNull);
      expect(StoreValidators.phone('03-1234 abcd'), isNotNull);
      expect(StoreValidators.phone('03+1234 5678'), isNotNull);
      expect(StoreValidators.phone('(03) 1234 5678'), isNotNull);
    });

    test('slot capacity: whole number 1 to 50', () {
      expect(StoreValidators.slotCapacity('1'), isNull);
      expect(StoreValidators.slotCapacity('50'), isNull);
      expect(StoreValidators.slotCapacity('0'), isNotNull);
      expect(StoreValidators.slotCapacity('51'), isNotNull);
      expect(StoreValidators.slotCapacity(''), isNotNull);
    });

    test('email: empty ok, valid shape, at most 120', () {
      expect(StoreValidators.email(''), isNull);
      expect(StoreValidators.email('kopi@example.test'), isNull);
      expect(StoreValidators.email('kopi@example'), isNotNull);
      expect(StoreValidators.email('no spaces@example.test'), isNotNull);
      expect(StoreValidators.email('${'a' * 110}@example.test'), isNotNull);
    });
  });

  group('screen', () {
    testWidgets('fills the fields from the store; Save waits for an edit', (
      t,
    ) async {
      await _pump(t);
      expect(find.text('Kopi Corner (demo)'), findsOneWidget);
      expect(find.text('Coffee and kaya toast'), findsOneWidget);
      expect(find.text('Block B, ground floor'), findsOneWidget);
      expect(find.text('03-1234 5678'), findsOneWidget);
      expect(find.text('kopi@example.test'), findsOneWidget);
      expect(_save(t).onPressed, isNull);
      await typeKey(t, 'store-description', 'Coffee, kaya toast and tea');
      expect(_save(t).onPressed, isNotNull);
      // Undoing the edit is clean again.
      await typeKey(t, 'store-description', 'Coffee and kaya toast');
      expect(_save(t).onPressed, isNull);
    });

    testWidgets('a hidden stall shows the notice; an active one does not', (
      t,
    ) async {
      await _pump(t, repo: FakePartnerStoreRepo(storeOf(isActive: false)));
      expect(find.text('Your stall is hidden by an admin'), findsOneWidget);
      final banner = t.widget<SfInlineBanner>(find.byType(SfInlineBanner));
      expect(banner.variant, SfBannerVariant.warning);
    });

    testWidgets('admin-hidden stall: banner carries the reason', (t) async {
      await _pump(
        t,
        repo: FakePartnerStoreRepo(
          storeOf(isActive: false, hiddenReason: 'Hygiene check'),
        ),
      );
      expect(
        find.text('Your stall is hidden by an admin: Hygiene check'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('no notice while the stall is active', (t) async {
      await _pump(t);
      expect(find.text('Your stall is hidden by an admin'), findsNothing);
    });

    testWidgets('saves trimmed values; empty optional fields go as null', (
      t,
    ) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-name', '  Kopi Corner 2  ');
      await typeKey(t, 'store-description', '   ');
      await typeKey(t, 'store-address', '');
      await _tapSave(t);
      expect(repo.patches, [
        {
          'name': 'Kopi Corner 2',
          'description': null,
          'address': null,
          'phone': '03-1234 5678',
          'email': 'kopi@example.test',
          'slot_capacity': 10,
        },
      ]);
      expect(find.text('Store details saved'), findsOneWidget);
      expect(repo.current.name, 'Kopi Corner 2');
      expect(_save(t).onPressed, isNull);
    });

    testWidgets('client rules block the request and show messages', (t) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-name', 'A');
      await typeKey(t, 'store-description', 'x' * 501);
      await typeKey(t, 'store-address', 'x' * 201);
      await typeKey(t, 'store-phone', '12-ab');
      await typeKey(t, 'store-email', 'nope');
      await _tapSave(t);
      expect(repo.patches, isEmpty);
      for (final message in [
        'Enter a name, 2 to 80 characters.',
        'Description can be at most 500 characters.',
        'Address can be at most 200 characters.',
        'Enter a phone number of 7 to 20 digits, like 03-1234 5678.',
        'Enter a valid email, like stall@example.com.',
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
    });

    testWidgets('server 422 errors land under their fields', (t) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-name', 'Teh Stall (demo)');
      repo.failWith = const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'name': ['That name is already taken.'],
          'email': ['The email must be valid.'],
        },
      );
      await _tapSave(t);
      expect(find.text('That name is already taken.'), findsOneWidget);
      expect(find.text('The email must be valid.'), findsOneWidget);
      expect(find.byType(SfInlineBanner), findsNothing);
      // Editing a field clears its server message.
      await typeKey(t, 'store-name', 'Teh Stall 2');
      await t.pump();
      expect(find.text('That name is already taken.'), findsNothing);
    });

    testWidgets('slot capacity: shows the stored value and its helper', (
      t,
    ) async {
      await _pump(t, repo: FakePartnerStoreRepo(storeOf(slotCapacity: 12)));
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Orders one pickup time can take'), findsOneWidget);
    });

    testWidgets('slot capacity: saves a new number as an int', (t) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-slot-capacity', '25');
      await _tapSave(t);
      expect(repo.patches.single['slot_capacity'], 25);
      expect(repo.current.slotCapacity, 25);
    });

    testWidgets('slot capacity: 0, 51 and empty are rejected before saving', (
      t,
    ) async {
      final repo = await _pump(t);
      for (final bad in ['0', '51', '']) {
        await typeKey(t, 'store-slot-capacity', bad);
        await _tapSave(t);
        expect(find.text('Enter a number from 1 to 50.'), findsOneWidget);
      }
      expect(repo.patches, isEmpty);
    });

    testWidgets('slot capacity: a server 422 shows under the field', (t) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-slot-capacity', '20');
      repo.failWith = const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'slot_capacity': ['The slot capacity must be at most 50.'],
        },
      );
      await _tapSave(t);
      expect(
        find.text('The slot capacity must be at most 50.'),
        findsOneWidget,
      );
      expect(find.byType(SfInlineBanner), findsNothing);
    });

    testWidgets('a 422 about an unknown field becomes the banner', (t) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-name', 'Another');
      repo.failWith = const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'logo': ['Not allowed.'],
        },
      );
      await _tapSave(t);
      expect(find.text('Not allowed.'), findsOneWidget);
    });

    testWidgets('a network failure becomes the banner and keeps the edit', (
      t,
    ) async {
      final repo = await _pump(t);
      await typeKey(t, 'store-name', 'Another');
      repo.failWith = const ApiNetworkException();
      await _tapSave(t);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('Another'), findsOneWidget);
      expect(_save(t).onPressed, isNotNull);
    });
  });

  group('screen states', () {
    testWidgets('loading, then the form', (t) async {
      final gate = Completer<void>();
      final repo = FakePartnerStoreRepo()..gate = gate.future;
      await pumpStore(t, repo);
      expect(find.bySemanticsLabel('Loading store'), findsOneWidget);
      gate.complete();
      await pumpMore(t);
      expect(find.byKey(const Key('store-name')), findsOneWidget);
    });

    testWidgets('a failed load shows an error with Try again', (t) async {
      final repo = FakePartnerStoreRepo()
        ..failWith = const ApiNetworkException();
      await pumpStore(t, repo);
      expect(find.byType(SfErrorState), findsOneWidget);
      await t.tap(find.text('Try again'));
      await pumpMore(t);
      expect(find.byKey(const Key('store-name')), findsOneWidget);
    });
  });

  group('photo', () {
    testWidgets('picking uploads at once and shows the new photo', (t) async {
      final repo = await _pump(t);
      await tapKey(t, 'food-photo-button');
      await t.tap(find.text('Choose from gallery'));
      await pumpMore(t);
      expect(repo.uploads, ['food.jpg']);
      expect(find.text('Photo updated'), findsOneWidget);
      expect(repo.current.imageUrl, isNotNull);
    });

    testWidgets('no Remove photo without a photo', (t) async {
      await _pump(t);
      await tapKey(t, 'food-photo-button');
      expect(find.text('Choose from gallery'), findsOneWidget);
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('Remove photo deletes it at once', (t) async {
      final repo = await _pump(
        t,
        repo: FakePartnerStoreRepo(
          storeOf(imageUrl: 'http://127.0.0.1:1/shop.jpg'),
        ),
      );
      await tapKey(t, 'food-photo-button');
      await t.tap(find.text('Remove photo'));
      await pumpMore(t);
      expect(repo.imageRemovals, 1);
      expect(find.text('Photo removed'), findsOneWidget);
      expect(repo.current.imageUrl, isNull);
    });

    testWidgets('an upload failure stays in the sheet as a banner', (t) async {
      final repo = await _pump(t);
      await tapKey(t, 'food-photo-button');
      repo.failWith = const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'image': ['The image must be at least 256 px.'],
        },
      );
      await t.tap(find.text('Choose from gallery'));
      await pumpMore(t);
      expect(find.byType(SfPhotoSheet), findsOneWidget);
      expect(find.byType(SfInlineBanner), findsOneWidget);
    });
  });

  group('hours row', () {
    testWidgets('summarises the week and opens the editor', (t) async {
      await _pump(t);
      expect(find.text('Mon–Fri 08:00–17:00 · Sat–Sun closed'), findsOneWidget);
      await tapKey(t, 'store-hours-row');
      expect(find.text('Save hours'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('200% text in $mode: nothing overflows', (t) async {
        await _pump(
          t,
          repo: FakePartnerStoreRepo(storeOf(isActive: false, paused: true)),
          textScale: 2,
          themeMode: mode,
        );
        expect(t.takeException(), isNull);
        await t.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -2000),
        );
        await t.pump();
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('fields and rows are 48 dp or taller', (t) async {
      await _pump(t);
      for (final key in ['store-name', 'store-phone', 'store-email']) {
        expect(
          t.getSize(find.byKey(Key(key))).height,
          greaterThanOrEqualTo(48),
          reason: key,
        );
      }
      await t.ensureVisible(find.byKey(const Key('store-hours-row')));
      expect(
        t.getSize(find.byKey(const Key('store-hours-row'))).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
