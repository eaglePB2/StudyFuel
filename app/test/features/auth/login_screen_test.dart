import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/forgot_password_screen.dart';
import 'package:studyfuel/features/auth/register_screen.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';
import '../../support/brand_finders.dart';

Future<void> _fill(WidgetTester tester) async {
  await typeInto(tester, 'Email', 'aina@student.example.edu');
  await typeInto(tester, 'Password', 'secret123');
}

void main() {
  testWidgets('renders the form', (tester) async {
    await pumpAuthApp(tester, gatedRoutes({}));
    expect(brandLogo(SfBrand.studyfuel), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.byType(SfInlineBanner), findsNothing);
  });

  group('validation', () {
    testWidgets('on blur: empty and malformed email', (tester) async {
      await pumpAuthApp(tester, gatedRoutes({}));
      await tester.tap(fieldFor('Email'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsNothing);
      await tester.tap(fieldFor('Password'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsOneWidget);

      await typeInto(tester, 'Email', 'not-an-email');
      await tester.tap(fieldFor('Password'));
      await tester.pump();
      await tester.tap(fieldFor('Email'));
      await tester.pump();
      await tester.tap(fieldFor('Password'));
      await tester.pump();
      expect(find.textContaining('Enter a valid email'), findsOneWidget);

      // Fixing the value clears the message while typing.
      await typeInto(tester, 'Email', 'aina@student.example.edu');
      expect(find.textContaining('Enter a valid email'), findsNothing);
    });

    testWidgets('on blur: empty password', (tester) async {
      await pumpAuthApp(tester, gatedRoutes({}));
      await tester.tap(fieldFor('Password'));
      await tester.pump();
      await tester.tap(fieldFor('Email'));
      await tester.pump();
      expect(find.text('Enter your password.'), findsOneWidget);
    });

    testWidgets('on submit: every rule, focus on first invalid', (
      tester,
    ) async {
      final adapter = gatedRoutes({});
      await pumpAuthApp(tester, adapter);
      await tester.tap(find.text('Log in'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(hasFocus(tester, fieldFor('Email')), isTrue);
      expect(adapter.requests, isEmpty);

      await typeInto(tester, 'Email', 'aina@student.example.edu');
      await tester.tap(find.text('Log in'));
      await tester.pump();
      expect(hasFocus(tester, fieldFor('Password')), isTrue);
      expect(adapter.requests, isEmpty);
    });
  });

  group('server errors', () {
    testWidgets('field errors land under their field', (tester) async {
      await pumpAuthApp(
        tester,
        gatedRoutes({
          loginRoute: (_) => jsonResponse(422, {
            'message': 'invalid',
            'errors': {
              'email': ['The email is not accepted.'],
            },
          }),
        }),
      );
      await _fill(tester);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(find.text('The email is not accepted.'), findsOneWidget);
      expect(find.byType(SfInlineBanner), findsNothing);
      expect(hasFocus(tester, fieldFor('Email')), isTrue);
    });

    final codes = <String, (int, Map<String, dynamic>)>{
      'invalid_credentials': (
        422,
        {'message': 'x', 'code': 'invalid_credentials'},
      ),
      'account_deactivated': (
        403,
        {'message': 'x', 'code': 'account_deactivated'},
      ),
      'throttled': (
        429,
        {'message': 'x', 'code': 'throttled', 'retry_after': 42},
      ),
      'server error': (500, {'message': 'boom'}),
    };
    for (final entry in codes.entries) {
      testWidgets('banner for ${entry.key}', (tester) async {
        final (status, body) = entry.value;
        await pumpAuthApp(
          tester,
          gatedRoutes({loginRoute: (_) => jsonResponse(status, body)}),
        );
        await _fill(tester);
        await tester.tap(find.text('Log in'));
        await tester.pumpAndSettle();
        final banner = tester.widget<SfInlineBanner>(
          find.byType(SfInlineBanner),
        );
        final expected = switch (entry.key) {
          'server error' => messageFor(const ApiServerException(500)),
          'throttled' => messageFor(const ApiThrottledException('x', 42)),
          final code => messageFor(ApiValidationException('x', code: code)),
        };
        expect(banner.message, expected);
        expect(banner.variant, SfBannerVariant.error);
        expect(find.text('Log in'), findsOneWidget); // button usable again
      });
    }

    testWidgets('banner when offline', (tester) async {
      await pumpAuthApp(
        tester,
        GatedAdapter(
          (o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          ),
        ),
      );
      await _fill(tester);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        messageFor(const ApiNetworkException()),
      );
    });
  });

  testWidgets('loading blocks a second submit', (tester) async {
    final adapter = gatedRoutes({
      loginRoute: (_) => jsonResponse(200, authBody(verified: true)),
    });
    await pumpAuthApp(tester, adapter);
    await _fill(tester);
    adapter.hold();
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(SfButton).first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(adapter.count(loginRoute), 1);
    adapter.release();
    await tester.pumpAndSettle();
    expect(adapter.count(loginRoute), 1);
  });

  group('success', () {
    testWidgets('verified student lands on the menu', (tester) async {
      final adapter = gatedRoutes({
        loginRoute: (_) => jsonResponse(200, authBody(verified: true)),
      });
      final c = await pumpAuthApp(tester, adapter);
      await _fill(tester);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(c.read(sessionProvider), isA<SessionSignedIn>());
      expect(locationOf(c), Routes.studentMenu);
      expect(adapter.lastBody(loginRoute), {
        'email': 'aina@student.example.edu',
        'password': 'secret123',
        'device_name': 'Studyfuel app',
      });
    });

    testWidgets('unverified student is sent to verify', (tester) async {
      final c = await pumpAuthApp(
        tester,
        gatedRoutes({loginRoute: (_) => jsonResponse(200, authBody())}),
      );
      await _fill(tester);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(locationOf(c), Routes.verify);
    });
  });

  testWidgets('shows the success banner after a password reset', (
    tester,
  ) async {
    final c = await pumpAuthApp(tester, gatedRoutes({}));
    // Arrives from the reset screen, as in the real flow.
    c.read(routerProvider).go(Routes.reset);
    await tester.pumpAndSettle();
    c.read(routerProvider).go('/login?reset=1');
    await tester.pumpAndSettle();
    final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
    expect(banner.message, 'Password updated. Log in.');
    expect(banner.variant, SfBannerVariant.success);
  });

  testWidgets('shows the banner when Login stayed in the stack under Forgot', (
    tester,
  ) async {
    // Real flow: Login -> push Forgot -> reset -> go(/login?reset=1), which
    // reuses Login's existing state instead of creating a new one.
    final c = await pumpAuthApp(tester, gatedRoutes({}));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    c.read(routerProvider).go('/login?reset=1');
    await tester.pumpAndSettle();
    final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
    expect(banner.message, 'Password updated. Log in.');
  });

  testWidgets('links go to register and forgot', (tester) async {
    final c = await pumpAuthApp(tester, gatedRoutes({}));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    c.read(routerProvider).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });
}
