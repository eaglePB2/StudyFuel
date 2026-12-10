import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import '../../support/cart_support.dart';
import '../../support/partner_harness.dart';

Future<void> _idle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _Rig {
  _Rig(this.container, this.repo, this.player);

  final ProviderContainer container;
  final FakePartnerRepo repo;
  final FakeAlertPlayer player;

  /// The banner list, with the alert provider kept alive like the screen does.
  ProviderSubscription<dynamic> open() =>
      container.listen(newOrderAlertProvider, (_, _) {});

  List<int> get banner => [
    for (final o in container.read(newOrderAlertProvider)) o.id,
  ];

  Future<void> refresh() async {
    await container
        .read(partnerOrdersProvider(OrdersScope.active).notifier)
        .refresh();
    await _idle();
  }
}

Future<_Rig> _rig({
  required List<int> first,
  Map<String, Object> prefs = const {},
}) async {
  final repo = FakePartnerRepo()
    ..onList = (scope, page) async =>
        partnerPage([for (final id in first) partnerOrder(id: id)]);
  final player = FakeAlertPlayer();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(await testPrefs(prefs)),
      partnerOrdersRepositoryProvider.overrideWithValue(repo),
      alertPlayerProvider.overrideWithValue(player),
    ],
  );
  addTearDown(container.dispose);
  return _Rig(container, repo, player);
}

void _serve(_Rig rig, List<int> ids, {String status = 'paid'}) =>
    rig.repo.onList = (scope, page) async => partnerPage([
      for (final id in ids) partnerOrder(id: id, status: status),
    ]);

void main() {
  group('newPaidIds', () {
    test('no previous snapshot: nothing is new', () {
      expect(newPaidIds(null, {1, 2}), isEmpty);
    });

    test('ids missing from the previous snapshot are new', () {
      expect(newPaidIds({1, 2}, {1, 2, 3, 4}), {3, 4});
    });

    test('removed ids do not alert', () {
      expect(newPaidIds({1, 2, 3}, {1}), isEmpty);
    });

    test('an empty first snapshot makes every later id new', () {
      expect(newPaidIds(<int>{}, {5}), {5});
    });
  });

  group('NewOrderAlertNotifier', () {
    test('the first load is silent', () async {
      final rig = await _rig(first: [1, 2]);
      rig.open();
      await _idle();
      expect(rig.banner, isEmpty);
      expect(rig.player.plays, 0);
    });

    test('a new paid id shows the banner and plays once', () async {
      final rig = await _rig(first: [1]);
      rig.open();
      await _idle();
      _serve(rig, [1, 2]);
      await rig.refresh();
      expect(rig.banner, [2]);
      expect(rig.player.plays, 1);

      // The same id again is not new.
      await rig.refresh();
      expect(rig.player.plays, 1);
      expect(rig.banner, [2]);
    });

    test('several new ids at once alert once and all show', () async {
      final rig = await _rig(first: [1]);
      rig.open();
      await _idle();
      _serve(rig, [1, 2, 3]);
      await rig.refresh();
      expect(rig.banner, [2, 3]);
      expect(rig.player.plays, 1);
    });

    test('removed ids do not alert', () async {
      final rig = await _rig(first: [1, 2]);
      rig.open();
      await _idle();
      _serve(rig, [1]);
      await rig.refresh();
      expect(rig.banner, isEmpty);
      expect(rig.player.plays, 0);
    });

    test('orders that are not paid never alert', () async {
      final rig = await _rig(first: [1]);
      rig.open();
      await _idle();
      _serve(rig, [1, 2], status: 'preparing');
      await rig.refresh();
      expect(rig.banner, isEmpty);
      expect(rig.player.plays, 0);
    });

    test('muted: the banner shows but nothing plays', () async {
      final rig = await _rig(first: [1], prefs: {alertMutedKey: true});
      rig.open();
      await _idle();
      _serve(rig, [1, 2]);
      await rig.refresh();
      expect(rig.banner, [2]);
      expect(rig.player.plays, 0);
    });

    test('dismiss clears the banner', () async {
      final rig = await _rig(first: [1]);
      rig.open();
      await _idle();
      _serve(rig, [1, 2]);
      await rig.refresh();
      rig.container.read(newOrderAlertProvider.notifier).dismiss();
      expect(rig.banner, isEmpty);
    });

    test('a refresh after an error keeps the baseline', () async {
      final rig = await _rig(first: [1]);
      rig.open();
      await _idle();
      rig.repo.onList = (scope, page) async =>
          throw const ApiNetworkException();
      await rig.refresh();
      expect(rig.player.plays, 0);

      // Back online: 1 is still known, 2 is new.
      _serve(rig, [1, 2]);
      await rig.refresh();
      expect(rig.banner, [2]);
      expect(rig.player.plays, 1);
    });

    test('a first load that failed is still a first load', () async {
      final rig = await _rig(first: []);
      rig.repo.onList = (scope, page) async =>
          throw const ApiNetworkException();
      rig.open();
      await _idle();
      _serve(rig, [1, 2]);
      await rig.refresh();
      expect(rig.banner, isEmpty);
      expect(rig.player.plays, 0);
    });

    test('closing and re-opening the screen starts a new baseline', () async {
      final rig = await _rig(first: [1]);
      final first = rig.open();
      await _idle();
      first.close();
      await _idle();

      _serve(rig, [1, 2, 3]);
      rig.open();
      await _idle();
      expect(rig.banner, isEmpty);
      expect(rig.player.plays, 0);
    });
  });

  group('mute toggle', () {
    test('defaults to sound on and persists the choice', () async {
      final rig = await _rig(first: []);
      expect(rig.container.read(alertMutedProvider), isFalse);
      await rig.container.read(alertMutedProvider.notifier).toggle();
      expect(rig.container.read(alertMutedProvider), isTrue);
      expect(
        rig.container.read(sharedPreferencesProvider).getBool(alertMutedKey),
        isTrue,
      );
    });

    test('reads the stored value', () async {
      final rig = await _rig(first: [], prefs: {alertMutedKey: true});
      expect(rig.container.read(alertMutedProvider), isTrue);
    });
  });
}
