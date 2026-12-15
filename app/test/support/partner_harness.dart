import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/merchant_orders_screen.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';
import 'package:studyfuel/features/merchant_orders/scanner/camera_access.dart';
import 'package:studyfuel/features/merchant_orders/scanner/merchant_scan_screen.dart';
import 'package:studyfuel/features/merchant_orders/scanner/scanner_view.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import 'browse_harness.dart';
import 'cart_support.dart';
import 'partner_store_harness.dart';

/// PartnerOrder JSON as in docs/api/partner-orders-v1.md.
Map<String, dynamic> partnerOrderJson({
  int id = 501,
  String code = 'SF-7K3Q9P',
  String status = 'paid',
  String? collectedAt,
  String? refundedAt,
  String? pickupAt,
}) => {
  'id': id,
  'code': code,
  'status': status,
  'customer': 'Aina R.',
  'items': [
    {'name': 'Nasi Lemak Ayam', 'quantity': 2},
    {'name': 'Teh Tarik', 'quantity': 1},
  ],
  'item_count': 3,
  'total_sen': 1950,
  'paid_at': '2026-12-02T09:01:10+08:00',
  'ready_at': '2026-12-02T09:31:10+08:00',
  'status_times': {
    'paid': '2026-12-02T09:01:10+08:00',
    'preparing': null,
    'ready': null,
    'collected': collectedAt,
  },
  'refunded_at': refundedAt,
  'pickup_at': pickupAt,
};

PartnerOrder partnerOrder({
  int id = 501,
  String status = 'paid',
  String? collectedAt,
  String? refundedAt,
  String? pickupAt,
}) => PartnerOrder.fromJson(
  partnerOrderJson(
    id: id,
    code: 'SF-${id.toString().padLeft(6, '0')}',
    status: status,
    collectedAt: collectedAt,
    refundedAt: refundedAt,
    pickupAt: pickupAt,
  ),
);

PagedResult<PartnerOrder> partnerPage(
  List<PartnerOrder> orders, {
  int current = 1,
  int last = 1,
}) => PagedResult(
  items: orders,
  currentPage: current,
  lastPage: last,
  perPage: 20,
  total: orders.length,
);

/// A [PartnerOrdersRepository] whose every call is replaced by a test.
class FakePartnerRepo extends PartnerOrdersRepository {
  FakePartnerRepo() : super(Dio());

  Future<PagedResult<PartnerOrder>> Function(OrdersScope scope, int page)
  onList = (scope, page) async => partnerPage(const []);
  Future<PartnerOrder> Function(int id, OrderStatus status) onAdvance = (
    id,
    status,
  ) async => partnerOrder(id: id, status: status.name);
  Future<HandoverResult> Function(String? token, String? code) onHandover = (
    token,
    code,
  ) async => HandedOver(partnerOrder(status: 'collected'));

  final lists = <(OrdersScope, int)>[];
  final advanced = <(int, OrderStatus)>[];
  final handovers = <({String? token, String? code})>[];

  @override
  Future<PagedResult<PartnerOrder>> listOrders(
    OrdersScope scope, {
    int page = 1,
  }) {
    lists.add((scope, page));
    return onList(scope, page);
  }

  @override
  Future<PartnerOrder> advance(int id, OrderStatus status) {
    advanced.add((id, status));
    return onAdvance(id, status);
  }

  @override
  Future<HandoverResult> handover({String? pickupToken, String? code}) {
    handovers.add((token: pickupToken, code: code));
    return onHandover(pickupToken, code);
  }
}

class FakeAlertPlayer implements AlertPlayer {
  int plays = 0;

  @override
  Future<void> play() async => plays++;
}

class FakeCameraAccess implements CameraAccess {
  FakeCameraAccess({
    this.initial = CameraStatus.granted,
    this.afterRequest = CameraStatus.granted,
  });

  CameraStatus initial;
  CameraStatus afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraStatus> status() async => initial;

  @override
  Future<CameraStatus> request() async {
    requests++;
    return initial = afterRequest;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// Stands in for the camera: [scan] feeds a payload as if the camera saw it.
class FakeCamera {
  ValueChanged<String>? _onCode;

  ScannerViewBuilder get builder => (context, onCode) {
    _onCode = onCode;
    return const SizedBox.expand(key: Key('fake-camera'));
  };

  bool get isShown => _onCode != null;

  void scan(String payload) => _onCode!(payload);
}

class PartnerApp {
  PartnerApp({
    required this.router,
    required this.repo,
    required this.player,
    required this.camera,
    required this.access,
  });

  final GoRouter router;
  final FakePartnerRepo repo;
  final FakeAlertPlayer player;
  final FakeCamera camera;
  final FakeCameraAccess access;
}

/// Pumps [home] (default: the stall Orders screen) as `/` with the scanner
/// as a pushed route, all four platform seams faked.
Future<PartnerApp> pumpPartner(
  WidgetTester tester, {
  Widget home = const MerchantOrdersScreen(),
  FakePartnerRepo? repo,
  FakeCameraAccess? access,
  FakePartnerStoreRepo? storeRepo,
  Map<String, Object> prefs = const {},
  double textScale = 1.0,
  Size size = portrait,
  ThemeMode themeMode = ThemeMode.light,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fakeRepo = repo ?? FakePartnerRepo();
  final player = FakeAlertPlayer();
  final camera = FakeCamera();
  final fakeAccess = access ?? FakeCameraAccess();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => home),
      GoRoute(
        path: '/merchant/scan',
        builder: (context, state) => const MerchantScanScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await testPrefs(prefs)),
        partnerOrdersRepositoryProvider.overrideWithValue(fakeRepo),
        alertPlayerProvider.overrideWithValue(player),
        cameraAccessProvider.overrideWithValue(fakeAccess),
        scannerViewBuilderProvider.overrideWithValue(camera.builder),
        ...storeOverrides(storeRepo ?? FakePartnerStoreRepo()),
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
  return PartnerApp(
    router: router,
    repo: fakeRepo,
    player: player,
    camera: camera,
    access: fakeAccess,
  );
}

/// Waits for a bottom sheet / route animation to finish.
Future<void> pumpSheet(WidgetTester tester) async {
  await settle(tester);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await pumpSheet(tester);
}
