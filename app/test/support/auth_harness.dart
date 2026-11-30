import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';

import 'auth_fixtures.dart';
import 'cart_support.dart';
import 'fakes.dart';

/// Routed adapter that can hold every response until [release] is called, to
/// test loading states.
class GatedAdapter extends FakeAdapter {
  GatedAdapter(super.handler);

  Completer<void>? _gate;

  void hold() => _gate = Completer<void>();

  void release() => _gate?.complete();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final gate = _gate;
    if (gate != null) await gate.future;
    return handler(options);
  }

  /// Requests seen for `METHOD path`.
  int count(String route) =>
      requests.where((r) => '${r.method} ${r.path}' == route).length;

  /// JSON body of the last request for `METHOD path`.
  Map<String, dynamic> lastBody(String route) =>
      requests.lastWhere((r) => '${r.method} ${r.path}' == route).data
          as Map<String, dynamic>;
}

const meRoute = 'GET /v1/auth/me';
const loginRoute = 'POST /v1/auth/login';
const registerRoute = 'POST /v1/auth/register';
const verifyRoute = 'POST /v1/auth/email/verify';
const resendRoute = 'POST /v1/auth/email/resend';
const forgotRoute = 'POST /v1/auth/password/forgot';
const resetRoute = 'POST /v1/auth/password/reset';
const logoutRoute = 'POST /v1/auth/logout';

GatedAdapter gatedRoutes(
  Map<String, ResponseBody Function(RequestOptions o)> routes,
) => GatedAdapter((o) {
  final route = routes['${o.method} ${o.path}'];
  return route == null ? jsonResponse(404, {'message': 'nope'}) : route(o);
});

/// Pumps the whole app (real router and session) against [adapter]. With a
/// [token] the session restores through `/me`. Returns the container.
Future<ProviderContainer> pumpAuthApp(
  WidgetTester tester,
  GatedAdapter adapter, {
  String? token,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = InMemoryTokenStore(token);
  final container = ProviderContainer(
    overrides: [
      await emptyPrefsOverride(),
      tokenStoreProvider.overrideWithValue(store),
      dioProvider.overrideWith(
        (ref) => createApiClient(
          baseUrl: 'http://test/api',
          tokenStore: store,
          adapter: adapter,
          onUnauthorized: (e) =>
              ref.read(sessionProvider.notifier).handleUnauthorized(e),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: textScale == 1.0
          ? const StudyfuelApp()
          : _Scaled(scale: textScale),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

class _Scaled extends ConsumerWidget {
  const _Scaled({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    theme: SfTheme.light(),
    routerConfig: ref.watch(routerProvider),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
  );
}

String locationOf(ProviderContainer c) => c
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

/// `{token, user}` body of a successful login / register.
Map<String, dynamic> authBody({
  String role = 'student',
  bool verified = false,
}) => {'token': 'tok', 'user': userJson(role: role, verified: verified)};

/// The TextField inside the `SfTextField` labelled [label].
Finder fieldFor(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SfTextField && w.label == label),
  matching: find.byType(TextField),
);

/// The hidden TextField behind the code cells.
Finder codeField() => find.descendant(
  of: find.byType(SfCodeInput),
  matching: find.byType(TextField),
);

/// Types into the field labelled [label].
Future<void> typeInto(WidgetTester tester, String label, String text) async {
  await tester.enterText(fieldFor(label), text);
  await tester.pump();
}

/// Scrolls [finder] into view and taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await tester.pump();
}

bool hasFocus(WidgetTester tester, Finder textField) =>
    tester.widget<TextField>(textField.first).focusNode?.hasFocus ?? false;

/// Scrolls the field labelled [label] into view and taps it (focus).
Future<void> focusField(WidgetTester tester, String label) async {
  final f = fieldFor(label);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

/// Lets queued async work (Dio interceptors, notifier) run without waiting
/// for endless animations such as the loading spinner.
Future<void> pumpBriefly(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 50));
