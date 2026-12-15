import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store_repository.dart';
import 'package:studyfuel/features/merchant_store/hours_editor_screen.dart';
import 'package:studyfuel/features/merchant_store/merchant_store_screen.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

import 'browse_harness.dart';
import 'cart_support.dart';
import 'partner_menu_harness.dart' show pickedPhoto;

/// A local wall clock the tests move by hand. Local on purpose: the app shows
/// local times, so tests do not depend on the machine's zone.
class FakeClock {
  DateTime now = DateTime(2026, 12, 3, 14);

  DateTime call() => now;

  /// ISO time with offset, [minutes] from now (as the server sends it).
  String inMinutes(int minutes) =>
      now.add(Duration(minutes: minutes)).toUtc().toIso8601String();

  /// Moves the clock and the fake-async time together.
  Future<void> elapse(WidgetTester tester, Duration d) async {
    now = now.add(d);
    await tester.pump(d);
  }
}

Map<String, dynamic> hoursJson(
  int weekday, {
  String opens = '08:00',
  String closes = '17:00',
  String? breakStarts,
  String? breakEnds,
}) => {
  'weekday': weekday,
  'opens_at': opens,
  'closes_at': closes,
  'break_starts_at': breakStarts,
  'break_ends_at': breakEnds,
};

/// Store JSON as in docs/api/partner-store-v1.md. Default week: Monday to
/// Friday 08:00-17:00.
Map<String, dynamic> storeJson({
  String name = 'Kopi Corner (demo)',
  String? description = 'Coffee and kaya toast',
  String? address = 'Block B, ground floor',
  String? phone = '03-1234 5678',
  String? email = 'kopi@example.test',
  String? imageUrl,
  bool isActive = true,
  bool paused = false,
  String? pausedUntil,
  List<Map<String, dynamic>>? hours,
  String? hiddenReason,
  int slotCapacity = 10,
}) => {
  'id': 3,
  'name': name,
  'description': description,
  'address': address,
  'phone': phone,
  'email': email,
  'image_url': imageUrl,
  'is_active': isActive,
  'is_open_now': !paused,
  'pause': {'paused': paused, 'paused_until': pausedUntil},
  'hours': hours ?? [for (var d = 1; d <= 5; d++) hoursJson(d)],
  'admin_hidden': hiddenReason == null ? null : {'reason': hiddenReason},
  'slot_capacity': slotCapacity,
};

PartnerStore storeOf({
  String name = 'Kopi Corner (demo)',
  String? description = 'Coffee and kaya toast',
  String? imageUrl,
  bool isActive = true,
  bool paused = false,
  String? pausedUntil,
  List<Map<String, dynamic>>? hours,
  String? hiddenReason,
  int slotCapacity = 10,
}) => PartnerStore.fromJson(
  storeJson(
    name: name,
    description: description,
    imageUrl: imageUrl,
    isActive: isActive,
    paused: paused,
    pausedUntil: pausedUntil,
    hours: hours,
    hiddenReason: hiddenReason,
    slotCapacity: slotCapacity,
  ),
);

/// A [PartnerStoreRepository] holding one store in memory. Every call is
/// logged. Set [failWith] to make the next call throw it.
class FakePartnerStoreRepo extends PartnerStoreRepository {
  FakePartnerStoreRepo([PartnerStore? store, FakeClock? clock])
    : current = store ?? storeOf(),
      clock = clock ?? FakeClock(),
      super(Dio());

  PartnerStore current;
  final FakeClock clock;
  Object? failWith;

  /// Completes to let `get` answer (loading states).
  Future<void>? gate;

  var gets = 0;
  final patches = <Map<String, dynamic>>[];
  final hoursSent = <List<Map<String, dynamic>>>[];
  final pauses = <int?>[];
  var resumes = 0;
  final uploads = <String>[];
  var imageRemovals = 0;

  PartnerStore _answer(PartnerStore next) {
    final error = failWith;
    if (error != null) {
      failWith = null;
      throw error;
    }
    return current = next;
  }

  Map<String, dynamic> get _json => storeJson(
    name: current.name,
    description: current.description,
    address: current.address,
    phone: current.phone,
    email: current.email,
    imageUrl: current.imageUrl,
    isActive: current.isActive,
    slotCapacity: current.slotCapacity,
    paused: current.pause.paused,
    pausedUntil: current.pause.pausedUntil?.toIso8601String(),
    hours: [
      for (final h in current.hours)
        hoursJson(
          h.weekday,
          opens: h.opensAt,
          closes: h.closesAt,
          breakStarts: h.breakStartsAt,
          breakEnds: h.breakEndsAt,
        ),
    ],
  );

  @override
  Future<PartnerStore> get() async {
    gets++;
    await gate;
    return _answer(current);
  }

  @override
  Future<PartnerStore> update(Map<String, dynamic> patch) async {
    patches.add(patch);
    return _answer(
      PartnerStore.fromJson({
        ..._json,
        for (final e in patch.entries) e.key: e.value,
      }),
    );
  }

  @override
  Future<PartnerStore> setHours(List<Map<String, dynamic>> hours) async {
    hoursSent.add(hours);
    return _answer(PartnerStore.fromJson({..._json, 'hours': hours}));
  }

  @override
  Future<PartnerStore> uploadImage({
    required String path,
    required String filename,
  }) async {
    uploads.add(filename);
    return _answer(
      PartnerStore.fromJson({..._json, 'image_url': 'http://x/$filename'}),
    );
  }

  @override
  Future<PartnerStore> removeImage() async {
    imageRemovals++;
    return _answer(PartnerStore.fromJson({..._json, 'image_url': null}));
  }

  @override
  Future<PartnerStore> pause(int? minutes) async {
    pauses.add(minutes);
    return _answer(
      PartnerStore.fromJson({
        ..._json,
        'is_open_now': false,
        'pause': {
          'paused': true,
          'paused_until': minutes == null ? null : clock.inMinutes(minutes),
        },
      }),
    );
  }

  @override
  Future<PartnerStore> resume() async {
    resumes++;
    return _answer(
      PartnerStore.fromJson({
        ..._json,
        'is_open_now': true,
        'pause': {'paused': false, 'paused_until': null},
      }),
    );
  }
}

/// Overrides every store test needs: the fake repo and the fake clock.
List<Override> storeOverrides(FakePartnerStoreRepo repo) => [
  partnerStoreRepositoryProvider.overrideWithValue(repo),
  storeClockProvider.overrideWithValue(repo.clock.call),
  foodImagePickerProvider.overrideWithValue((_) async => pickedPhoto),
];

/// Pumps [home] (default: the Store tab) as `/`, with the hours editor as a
/// pushed route, the API answered by [repo].
Future<GoRouter> pumpStore(
  WidgetTester tester,
  FakePartnerStoreRepo repo, {
  Widget home = const MerchantStoreScreen(),
  Size size = portrait,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: Routes.merchantStoreHours,
        builder: (_, _) => const HoursEditorScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs({})),
        ...storeOverrides(repo),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: SfTheme.light(),
        darkTheme: SfTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await settle(tester);
  return router;
}
