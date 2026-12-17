import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/components/components.dart' show SfBrand;
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/redirect.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

import '../../support/brand_finders.dart';
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/cart_support.dart';
import '../../support/fakes.dart';
import '../../support/session_overrides.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester,
  Override session, {
  bool settle = true,
}) async {
  final container = ProviderContainer(
    overrides: [
      await emptyPrefsOverride(),
      session,
      dioProvider.overrideWithValue(browseDio(browseAdapter())),
      healthRepositoryProvider.overrideWithValue(
        const FakeHealthRepository(HealthStatus.ok),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const StudyfuelApp(),
    ),
  );
  // The splash spinner animates forever, so it cannot settle.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return container;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).routeInformationProvider.value.uri.path;

SessionState _in(UserRole role, {bool verified = true}) =>
    SessionSignedIn(testUser(role: role, verified: verified));

typedef _Case = (String, SessionState, String, String?);

void main() {
  group('redirectFor matrix', () {
    const out = SessionSignedOut();
    const loading = SessionLoading();
    const failed = SessionStartupError(ApiNetworkException());
    final unverified = _in(UserRole.student, verified: false);
    final student = _in(UserRole.student);
    final merchant = _in(UserRole.merchant);
    final admin = _in(UserRole.admin);

    // (label, session, current path, expected redirect or null = stay)
    final cases = <_Case>[
      ('loading', loading, '/', Routes.splash),
      ('loading', loading, Routes.login, Routes.splash),
      ('loading', loading, Routes.splash, null),
      ('startup error', failed, '/student/menu', Routes.splash),
      ('startup error', failed, Routes.splash, null),
      ('signed out', out, '/', Routes.login),
      ('signed out', out, Routes.splash, Routes.login),
      ('signed out', out, Routes.studentMenu, Routes.login),
      ('signed out', out, Routes.verify, Routes.login),
      ('signed out', out, Routes.login, null),
      ('signed out', out, Routes.register, null),
      ('signed out', out, Routes.forgot, null),
      ('signed out', out, Routes.reset, null),
      ('unverified student', unverified, '/', Routes.verify),
      ('unverified student', unverified, Routes.studentMenu, Routes.verify),
      ('unverified student', unverified, Routes.login, Routes.verify),
      ('unverified student', unverified, Routes.verify, null),
      ('student', student, Routes.studentCart, null),
      ('student', student, Routes.search, null),
      ('student', student, '/merchants/3', null),
      ('student', student, '/foods/41', null),
      ('student', student, '/merchants/abc', null),
      ('student', student, '/student/orders/501', null),
      ('student', student, '/foods/41/reviews', null),
      ('signed out', out, '/student/orders/501', Routes.login),
      ('signed out', out, '/foods/41/reviews', Routes.login),
      ('merchant', merchant, '/student/orders/501', Routes.merchantOrders),
      ('merchant', merchant, '/foods/41/reviews', Routes.merchantOrders),
      ('admin', admin, '/student/orders/501', Routes.admin),
      ('student', student, '/merchantsX', Routes.studentMenu),
      ('signed out', out, Routes.search, Routes.login),
      ('signed out', out, '/merchants/3', Routes.login),
      ('signed out', out, '/foods/41', Routes.login),
      ('unverified student', unverified, '/foods/41', Routes.verify),
      ('loading', loading, '/foods/41', Routes.splash),
      ('merchant', merchant, '/merchants/3', Routes.merchantOrders),
      ('merchant', merchant, '/foods/41', Routes.merchantOrders),
      ('merchant', merchant, Routes.search, Routes.merchantOrders),
      ('admin', admin, '/foods/41', Routes.admin),
      ('admin', admin, Routes.search, Routes.admin),
      ('student', student, '/', Routes.studentMenu),
      ('student', student, Routes.login, Routes.studentMenu),
      ('student', student, Routes.register, Routes.studentMenu),
      ('student', student, Routes.verify, Routes.studentMenu),
      ('student', student, Routes.splash, Routes.studentMenu),
      ('student', student, Routes.merchantOrders, Routes.studentMenu),
      ('student', student, Routes.admin, Routes.studentMenu),
      ('merchant', merchant, Routes.merchantMenu, null),
      ('merchant', merchant, Routes.login, Routes.merchantOrders),
      ('merchant', merchant, Routes.studentMenu, Routes.merchantOrders),
      ('merchant', merchant, Routes.verify, Routes.merchantOrders),
      (
        'merchant',
        _in(UserRole.merchant, verified: false),
        '/',
        Routes.merchantOrders,
      ),
      ('admin', admin, Routes.admin, null),
      ('admin', admin, Routes.login, Routes.admin),
      ('admin', admin, Routes.studentMenu, Routes.admin),
      ('admin', _in(UserRole.admin, verified: false), '/', Routes.admin),
    ];

    for (final (label, session, path, expected) in cases) {
      test('$label at $path -> ${expected ?? 'stay'}', () {
        expect(redirectFor(session: session, location: path), expected);
      });
    }
  });

  group('router navigation', () {
    testWidgets('loading shows splash with progress', (t) async {
      final c = await _pump(t, sessionLoading(), settle: false);
      expect(_location(c), Routes.splash);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('startup error shows retry on splash', (t) async {
      final c = await _pump(t, startupError());
      expect(_location(c), Routes.splash);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('signed out lands on login, can open register', (t) async {
      final c = await _pump(t, signedOut());
      expect(_location(c), Routes.login);
      c.read(routerProvider).go(Routes.register);
      await t.pumpAndSettle();
      expect(_location(c), Routes.register);
      c.read(routerProvider).go(Routes.studentMenu);
      await t.pumpAndSettle();
      expect(_location(c), Routes.login);
    });

    testWidgets('unverified student lands on verify', (t) async {
      final c = await _pump(t, signedInAs(UserRole.student, verified: false));
      expect(_location(c), Routes.verify);
    });

    testWidgets('student lands on menu, blocked from /merchant', (t) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      expect(_location(c), Routes.studentMenu);
      expect(find.text('Our partners'), findsOneWidget);
      c.read(routerProvider).go(Routes.merchantOrders);
      await t.pumpAndSettle();
      expect(_location(c), Routes.studentMenu);
    });

    testWidgets('merchant lands on orders, blocked from /student', (t) async {
      final c = await _pump(t, signedInAs(UserRole.merchant));
      expect(_location(c), Routes.merchantOrders);
      c.read(routerProvider).go(Routes.studentCart);
      await t.pumpAndSettle();
      expect(_location(c), Routes.merchantOrders);
    });

    testWidgets('admin lands on placeholder', (t) async {
      final c = await _pump(t, signedInAs(UserRole.admin));
      expect(_location(c), Routes.admin);
      expect(find.text('Admin uses the web dashboard'), findsOneWidget);
      expect(brandLogo(SfBrand.studyfuel), findsOneWidget);
      expect(find.text('Studyfuel'), findsNothing);
    });

    testWidgets('log out on profile returns to login', (t) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      await t.tap(find.text('Profile'));
      await t.pumpAndSettle();
      await t.tap(find.text('Log out'));
      await t.pumpAndSettle();
      expect(_location(c), Routes.login);
    });

    testWidgets('deep links open for a verified student', (t) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      final router = c.read(routerProvider);
      for (final (path, text) in [
        ('/merchants/3', 'Coffee and toast'),
        ('/foods/41', 'Spicy'),
        ('/search', 'Popular tags'),
      ]) {
        router.go(path);
        await t.pumpAndSettle();
        expect(_location(c), path);
        expect(find.text(text), findsOneWidget, reason: path);
      }
    });

    testWidgets('deep links redirect signed-out users to login', (t) async {
      final c = await _pump(t, signedOut());
      final router = c.read(routerProvider);
      for (final path in ['/merchants/3', '/foods/41', '/search']) {
        router.go(path);
        await t.pumpAndSettle();
        expect(_location(c), Routes.login, reason: path);
      }
    });

    testWidgets('merchants cannot open student browse links', (t) async {
      final c = await _pump(t, signedInAs(UserRole.merchant));
      c.read(routerProvider).go('/foods/41');
      await t.pumpAndSettle();
      expect(_location(c), Routes.merchantOrders);
    });

    testWidgets('a link with a bad id shows the not-available state', (
      t,
    ) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      c.read(routerProvider).go('/foods/abc');
      await t.pumpAndSettle();
      expect(find.text('This food is no longer available'), findsOneWidget);
      c.read(routerProvider).go('/merchants/0');
      await t.pumpAndSettle();
      expect(find.text('This shop is no longer available'), findsOneWidget);
    });

    testWidgets('order and review pages open over the shell', (t) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      final router = c.read(routerProvider);

      await t.tap(find.text('Orders'));
      await t.pumpAndSettle();
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);

      // The test API has no orders: 404 is the not-available state.
      router.go('/student/orders/501');
      await t.pumpAndSettle();
      expect(_location(c), '/student/orders/501');
      expect(find.text('This order is no longer available'), findsOneWidget);
      router.go('/student/orders/abc');
      await t.pumpAndSettle();
      expect(find.text('This order is no longer available'), findsOneWidget);

      router.go('/foods/41/reviews');
      await t.pumpAndSettle();
      expect(_location(c), '/foods/41/reviews');
      expect(find.text('No reviews yet'), findsOneWidget);
      router.go('/foods/abc/reviews');
      await t.pumpAndSettle();
      expect(find.text('This food is no longer available'), findsOneWidget);
    });

    testWidgets('back from another tab returns to first tab, then exits', (
      t,
    ) async {
      final c = await _pump(t, signedInAs(UserRole.student));
      await t.tap(find.text('Cart'));
      await t.pumpAndSettle();
      expect(_location(c), Routes.studentCart);

      expect(await t.binding.handlePopRoute(), isTrue);
      await t.pumpAndSettle();
      expect(_location(c), Routes.studentMenu);

      // On the first tab back is not trapped: the app gets to exit.
      expect(await t.binding.handlePopRoute(), isFalse);
    });
  });
}
