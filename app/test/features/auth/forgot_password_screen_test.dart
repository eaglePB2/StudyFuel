import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show FocusManager;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, TextField;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/forgot_password_screen.dart';
import 'package:studyfuel/features/auth/reset_password_screen.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

const _email = 'aina@student.example.edu';

Future<(GatedAdapter, ProviderContainer)> _open(
  WidgetTester tester,
  GatedAdapter adapter,
) async {
  final c = await pumpAuthApp(tester, adapter);
  await tester.tap(find.text('Forgot password?'));
  await tester.pumpAndSettle();
  return (adapter, c);
}

Future<void> _send(WidgetTester tester) async {
  await tester.tap(find.text('Send code'));
  await tester.pumpAndSettle();
}

/// What the user sees after "Send code", independent of the account.
List<String> _afterSend(WidgetTester tester, ProviderContainer c) => [
  locationOf(c),
  tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
  tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).variant.name,
  tester.widget<TextField>(fieldFor('Email')).controller!.text,
];

void main() {
  testWidgets('renders the email field and Send code', (tester) async {
    await _open(tester, gatedRoutes({}));
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Reset your password'), findsOneWidget);
    expect(fieldFor('Email'), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
  });

  group('validation', () {
    testWidgets('on blur', (tester) async {
      final (adapter, _) = await _open(tester, gatedRoutes({}));
      await focusField(tester, 'Email');
      await typeInto(tester, 'Email', 'bad');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(find.textContaining('Enter a valid email'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('on submit: empty, then malformed; focus on the field', (
      tester,
    ) async {
      final (adapter, _) = await _open(tester, gatedRoutes({}));
      await tester.tap(find.text('Send code'));
      await tester.pump();
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(hasFocus(tester, fieldFor('Email')), isTrue);
      await typeInto(tester, 'Email', 'a@b');
      await tester.tap(find.text('Send code'));
      await tester.pump();
      expect(find.textContaining('Enter a valid email'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });
  });

  group('no account enumeration', () {
    /// One run per server outcome; every non-throttle result must look the
    /// same.
    final outcomes = <String, ResponseBody Function(RequestOptions)>{
      '202 for an existing account': (_) =>
          jsonResponse(202, {'message': 'sent'}),
      '202 for an unknown account': (_) =>
          jsonResponse(202, {'message': 'sent'}),
      '422 validation': (_) => jsonResponse(422, {
        'message': 'x',
        'errors': {
          'email': ['no such account'],
        },
      }),
      '500': (_) => jsonResponse(500, {'message': 'boom'}),
    };

    for (final e in outcomes.entries) {
      testWidgets(e.key, (tester) async {
        final (adapter, c) = await _open(
          tester,
          gatedRoutes({forgotRoute: e.value}),
        );
        await typeInto(tester, 'Email', _email);
        await _send(tester);
        expect(adapter.count(forgotRoute), 1);
        expect(adapter.lastBody(forgotRoute), {'email': _email});
        expect(find.byType(ResetPasswordScreen), findsOneWidget);
        expect(_afterSend(tester, c), [
          Routes.reset,
          ResetPasswordScreen.sentNotice,
          'info',
          _email,
        ]);
      });
    }
  });

  testWidgets('a rate limit shows a banner and stays here', (tester) async {
    final (adapter, c) = await _open(
      tester,
      gatedRoutes({
        forgotRoute: (_) => jsonResponse(429, {
          'message': 'x',
          'code': 'throttled',
          'retry_after': 20,
        }),
      }),
    );
    await typeInto(tester, 'Email', _email);
    await _send(tester);
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(
      tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
      messageFor(const ApiThrottledException('x', 20)),
    );
    expect(adapter.count(forgotRoute), 1);
    expect(locationOf(c), Routes.forgot);
  });

  testWidgets('offline shows the network banner and stays here', (
    tester,
  ) async {
    await _open(
      tester,
      GatedAdapter(
        (o) => throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
        ),
      ),
    );
    await typeInto(tester, 'Email', _email);
    await _send(tester);
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(
      tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
      messageFor(const ApiNetworkException()),
    );
  });

  testWidgets('loading blocks a second submit', (tester) async {
    final (adapter, _) = await _open(
      tester,
      gatedRoutes({
        forgotRoute: (_) => jsonResponse(202, {'message': 'ok'}),
      }),
    );
    await typeInto(tester, 'Email', _email);
    adapter.hold();
    await tester.tap(find.text('Send code'));
    await pumpBriefly(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(SfButton).first, warnIfMissed: false);
    await pumpBriefly(tester);
    expect(adapter.count(forgotRoute), 1);
    adapter.release();
    await tester.pumpAndSettle();
    expect(adapter.count(forgotRoute), 1);
  });
}
