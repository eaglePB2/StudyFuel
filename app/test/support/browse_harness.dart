import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

import 'auth_fixtures.dart';
import 'browse_fixtures.dart';
import 'cart_support.dart';
import 'fakes.dart';

/// Phone portrait, landscape phone, as used by the stress tests.
const portrait = Size(360, 800);
const landscape = Size(800, 360);

/// A [FakeAdapter] serving [browseRoutes] with [overrides] on top. Unrouted
/// requests answer 404 `not_found` like the real API.
FakeAdapter browseAdapter([
  Map<String, ResponseBody Function(RequestOptions o)> overrides = const {},
]) {
  final routes = {...browseRoutes(), ...overrides};
  return FakeAdapter((o) {
    final route = routes['${o.method} ${o.path}'];
    return route == null
        ? jsonResponse(404, {'message': 'Not found.', 'code': 'not_found'})
        : route(o);
  });
}

/// Pumps [screen] as the `/` route of a small router (push targets are text
/// stubs) with the browse API answered by [adapter]. Returns the router.
Future<GoRouter> pumpBrowseScreen(
  WidgetTester tester,
  Widget screen,
  FakeAdapter adapter, {
  Size size = portrait,
  double textScale = 1.0,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget stub(GoRouterState s) =>
      Scaffold(body: Center(child: Text('page ${s.uri.path}')));
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => screen),
      GoRoute(path: '/search', builder: (context, state) => stub(state)),
      GoRoute(path: '/merchants/:id', builder: (context, state) => stub(state)),
      GoRoute(path: '/foods/:id', builder: (context, state) => stub(state)),
      GoRoute(path: '/student/menu', builder: (context, state) => stub(state)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        await emptyPrefsOverride(),
        cartOwner(),
        dioProvider.overrideWithValue(browseDio(adapter)),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: SfTheme.light(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}

/// Settles the first frames without waiting for endless animations (the
/// skeleton pulse, progress spinners).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Asserts [finder] is ONE labelled, tappable semantics node with no
/// children (so a screen reader reads it once, in full).
void expectSingleNode(
  WidgetTester tester,
  Finder finder,
  String label, {
  bool tappable = true,
}) {
  final node = tester.getSemantics(finder);
  expect(
    node,
    matchesSemantics(label: label, isButton: tappable, hasTapAction: tappable),
  );
  var children = 0;
  node.visitChildren((_) {
    children++;
    return true;
  });
  expect(children, 0, reason: 'card must be one semantics node');
}

/// Scrolls the vertical scrollable [of] until [target] is visible.
Future<void> scrollTo(WidgetTester tester, Finder target, {Finder? of}) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: of ?? find.byType(Scrollable).first,
  );
}

/// Path of the top route, including pushed pages.
String topPath(GoRouter router) =>
    router.routerDelegate.currentConfiguration.last.matchedLocation;
