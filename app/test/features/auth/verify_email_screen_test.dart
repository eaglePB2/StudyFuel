import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, TextField;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

GatedAdapter _adapter({
  Map<String, ResponseBody Function(RequestOptions o)> extra = const {},
}) => gatedRoutes({
  meRoute: (_) => jsonResponse(200, {'user': userJson()}),
  logoutRoute: (_) => jsonResponse(204),
  ...extra,
});

Future<void> _enter(WidgetTester tester, String code) async {
  await tester.enterText(codeField(), code);
  await pumpBriefly(tester);
}

SfButton _button(WidgetTester tester, String label) =>
    tester.widget<SfButton>(find.widgetWithText(SfButton, label));

void main() {
  testWidgets('shows the email, the code input and the countdown', (
    tester,
  ) async {
    final c = await pumpAuthApp(tester, _adapter(), token: 'tok');
    expect(locationOf(c), Routes.verify);
    expect(find.textContaining('aina@student.example.edu'), findsOneWidget);
    expect(find.byType(SfCodeInput), findsOneWidget);
    expect(find.text('Verify'), findsOneWidget);
    expect(find.text('Resend in 60 s'), findsOneWidget);
    expect(find.text('Log out / use another account'), findsOneWidget);
  });

  group('verifying', () {
    testWidgets('auto-submits on the sixth digit and leaves the screen', (
      tester,
    ) async {
      final adapter = _adapter(
        extra: {
          verifyRoute: (_) =>
              jsonResponse(200, {'user': userJson(verified: true)}),
        },
      );
      final c = await pumpAuthApp(tester, adapter, token: 'tok');
      await _enter(tester, '12345');
      expect(adapter.count(verifyRoute), 0);
      await _enter(tester, '123456');
      await tester.pumpAndSettle();
      expect(adapter.count(verifyRoute), 1);
      expect(adapter.lastBody(verifyRoute), {'code': '123456'});
      expect(c.read(sessionProvider).user!.emailVerified, isTrue);
      expect(locationOf(c), Routes.studentMenu);
    });

    testWidgets('a pasted code with separators is cleaned and submitted', (
      tester,
    ) async {
      final adapter = _adapter(
        extra: {
          verifyRoute: (_) =>
              jsonResponse(200, {'user': userJson(verified: true)}),
        },
      );
      await pumpAuthApp(tester, adapter, token: 'tok');
      await _enter(tester, '123 456');
      await tester.pumpAndSettle();
      expect(adapter.lastBody(verifyRoute), {'code': '123456'});
    });

    testWidgets('Verify with fewer than 6 digits asks for the code', (
      tester,
    ) async {
      final adapter = _adapter();
      await pumpAuthApp(tester, adapter, token: 'tok');
      await _enter(tester, '123');
      await tester.tap(find.text('Verify'));
      await pumpBriefly(tester);
      expect(adapter.count(verifyRoute), 0);
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        'Enter the 6-digit code.',
      );
      expect(
        tester.widget<SfCodeInput>(find.byType(SfCodeInput)).isError,
        isTrue,
      );
    });

    for (final code in ['invalid_code', 'code_expired', 'too_many_attempts']) {
      testWidgets('$code: own copy, code cleared, error state', (tester) async {
        final adapter = _adapter(
          extra: {
            verifyRoute: (_) =>
                jsonResponse(422, {'message': 'x', 'code': code}),
          },
        );
        await pumpAuthApp(tester, adapter, token: 'tok');
        await _enter(tester, '111111');
        await tester.pumpAndSettle();
        final banner = tester.widget<SfInlineBanner>(
          find.byType(SfInlineBanner),
        );
        expect(
          banner.message,
          messageFor(ApiValidationException('x', code: code)),
        );
        expect(
          tester.widget<SfCodeInput>(find.byType(SfCodeInput)).isError,
          isTrue,
        );
        expect(tester.widget<TextField>(codeField()).controller!.text, '');
        if (code != 'invalid_code') {
          expect(banner.message, contains('Request a new'));
        }
        // Typing again clears the error state.
        await _enter(tester, '1');
        expect(
          tester.widget<SfCodeInput>(find.byType(SfCodeInput)).isError,
          isFalse,
        );
      });
    }

    testWidgets('invalid, expired and too-many copy are all different', (
      tester,
    ) async {
      final messages = {
        for (final c in ['invalid_code', 'code_expired', 'too_many_attempts'])
          messageFor(ApiValidationException('x', code: c)),
      };
      expect(messages, hasLength(3));
    });

    testWidgets('offline shows the network banner', (tester) async {
      final adapter = _adapter(
        extra: {
          verifyRoute: (o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          ),
        },
      );
      await pumpAuthApp(tester, adapter, token: 'tok');
      await _enter(tester, '111111');
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        messageFor(const ApiNetworkException()),
      );
    });

    testWidgets('loading blocks a second submit', (tester) async {
      final adapter = _adapter(
        extra: {
          verifyRoute: (_) =>
              jsonResponse(200, {'user': userJson(verified: true)}),
        },
      );
      await pumpAuthApp(tester, adapter, token: 'tok');
      adapter.hold();
      await _enter(tester, '123456');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(SfButton).first, warnIfMissed: false);
      await pumpBriefly(tester);
      expect(adapter.count(verifyRoute), 1);
      adapter.release();
      await tester.pumpAndSettle();
      expect(adapter.count(verifyRoute), 1);
    });
  });

  group('resend', () {
    testWidgets('countdown ticks and enables Resend at zero', (tester) async {
      await pumpAuthApp(tester, _adapter(), token: 'tok');
      expect(_button(tester, 'Resend in 60 s').onPressed, isNull);
      await tester.pump(const Duration(seconds: 18));
      expect(find.text('Resend in 42 s'), findsOneWidget);
      expect(_button(tester, 'Resend in 42 s').onPressed, isNull);
      await tester.pump(const Duration(seconds: 41));
      expect(find.text('Resend in 1 s'), findsOneWidget);
      expect(_button(tester, 'Resend in 1 s').onPressed, isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Resend code'), findsOneWidget);
      expect(_button(tester, 'Resend code').onPressed, isNotNull);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Resend code'), findsOneWidget);
    });

    testWidgets('resending confirms and restarts the countdown', (
      tester,
    ) async {
      final adapter = _adapter(
        extra: {
          resendRoute: (_) => jsonResponse(202, {'message': 'sent'}),
        },
      );
      await pumpAuthApp(tester, adapter, token: 'tok');
      await tester.pump(const Duration(seconds: 60));
      await tester.tap(find.text('Resend code'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(adapter.count(resendRoute), 1);
      final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
      expect(banner.variant, SfBannerVariant.success);
      expect(banner.message, 'We sent you a new code.');
      expect(find.textContaining('Resend in'), findsOneWidget);
      expect(_button(tester, 'Resend in 60 s').onPressed, isNull);
    });

    testWidgets('a throttled resend uses retry_after as the countdown', (
      tester,
    ) async {
      final adapter = _adapter(
        extra: {
          resendRoute: (_) => jsonResponse(429, {
            'message': 'x',
            'code': 'throttled',
            'retry_after': 17,
          }),
        },
      );
      await pumpAuthApp(tester, adapter, token: 'tok');
      await tester.pump(const Duration(seconds: 60));
      await tester.tap(find.text('Resend code'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Resend in 17 s'), findsOneWidget);
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        messageFor(const ApiThrottledException('x', 17)),
      );
      await tester.pump(const Duration(seconds: 17));
      expect(find.text('Resend code'), findsOneWidget);
    });
  });

  testWidgets('log out is always available and returns to login', (
    tester,
  ) async {
    final adapter = _adapter();
    final c = await pumpAuthApp(tester, adapter, token: 'tok');
    await tester.tap(find.text('Log out / use another account'));
    await tester.pumpAndSettle();
    expect(adapter.count(logoutRoute), 1);
    expect(c.read(sessionProvider), isA<SessionSignedOut>());
    expect(locationOf(c), Routes.login);
  });
}
