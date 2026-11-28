import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/redirect.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/user_role.dart';

import '../../support/fakes.dart';

Future<ProviderContainer> _pump(WidgetTester tester, UserRole? role) async {
  final container = ProviderContainer(
    overrides: [
      sessionProvider.overrideWith(() => FakeSessionNotifier(role)),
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
  await tester.pumpAndSettle();
  return container;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).routeInformationProvider.value.uri.path;

void main() {
  group('redirectFor', () {
    String? r(UserRole? role, String loc, {bool dev = true}) =>
        redirectFor(role: role, location: loc, devPickerEnabled: dev);

    test('signed out goes to dev picker, or login when disabled', () {
      expect(r(null, '/student/menu'), Routes.dev);
      expect(r(null, '/'), Routes.dev);
      expect(r(null, Routes.dev), isNull);
      expect(r(null, '/student/menu', dev: false), Routes.login);
      expect(r(null, Routes.login, dev: false), isNull);
      expect(r(null, Routes.dev, dev: false), Routes.login);
    });

    test('student stays in /student, is sent home otherwise', () {
      expect(r(UserRole.student, Routes.studentCart), isNull);
      expect(r(UserRole.student, Routes.merchantOrders), Routes.studentMenu);
      expect(r(UserRole.student, Routes.dev), Routes.studentMenu);
      expect(r(UserRole.student, '/'), Routes.studentMenu);
    });

    test('merchant stays in /merchant, is sent home otherwise', () {
      expect(r(UserRole.merchant, Routes.merchantMenu), isNull);
      expect(r(UserRole.merchant, Routes.studentMenu), Routes.merchantOrders);
      expect(r(UserRole.merchant, '/'), Routes.merchantOrders);
    });

    test('admin only sees the admin placeholder', () {
      expect(r(UserRole.admin, Routes.admin), isNull);
      expect(r(UserRole.admin, Routes.studentMenu), Routes.admin);
      expect(r(UserRole.admin, Routes.merchantOrders), Routes.admin);
    });
  });

  group('router navigation', () {
    testWidgets('signed out lands on dev picker', (tester) async {
      final c = await _pump(tester, null);
      expect(_location(c), Routes.dev);
      expect(find.text('Enter as Student'), findsOneWidget);
    });

    testWidgets('student lands on menu, blocked from /merchant', (t) async {
      final c = await _pump(t, UserRole.student);
      expect(_location(c), Routes.studentMenu);
      expect(find.text('Menu — coming in P3'), findsOneWidget);
      c.read(routerProvider).go(Routes.merchantOrders);
      await t.pumpAndSettle();
      expect(_location(c), Routes.studentMenu);
    });

    testWidgets('merchant lands on orders, blocked from /student', (t) async {
      final c = await _pump(t, UserRole.merchant);
      expect(_location(c), Routes.merchantOrders);
      c.read(routerProvider).go(Routes.studentCart);
      await t.pumpAndSettle();
      expect(_location(c), Routes.merchantOrders);
    });

    testWidgets('admin lands on placeholder', (t) async {
      final c = await _pump(t, UserRole.admin);
      expect(_location(c), Routes.admin);
      expect(find.text('Admin uses the web dashboard'), findsOneWidget);
    });

    testWidgets('switch role tile returns to dev picker', (t) async {
      final c = await _pump(t, UserRole.student);
      await t.tap(find.text('Profile'));
      await t.pumpAndSettle();
      await t.tap(find.text('Switch role (dev)'));
      await t.pumpAndSettle();
      expect(_location(c), Routes.dev);
    });

    testWidgets('back from another tab returns to first tab, then exits', (
      t,
    ) async {
      final c = await _pump(t, UserRole.student);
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

  group('dev picker disabled', () {
    Future<ProviderContainer> pumpDisabled(WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          devPickerEnabledProvider.overrideWithValue(false),
          sessionProvider.overrideWith(() => FakeSessionNotifier(null)),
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
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('signed out lands on /login, /dev shows no picker', (t) async {
      final c = await pumpDisabled(t);
      expect(_location(c), Routes.login);
      c.read(routerProvider).go(Routes.dev);
      await t.pumpAndSettle();
      expect(_location(c), Routes.login);
      expect(find.text('Enter as Student'), findsNothing);
    });
  });
}
