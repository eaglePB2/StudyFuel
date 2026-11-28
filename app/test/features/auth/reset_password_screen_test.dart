import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show FocusManager;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, TextField;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

const _email = 'aina@student.example.edu';

Future<GatedAdapter> _open(
  WidgetTester tester, {
  Map<String, ResponseBody Function(RequestOptions o)> routes = const {},
  GatedAdapter? adapter,
  String query = 'email=$_email&sent=1',
}) async {
  final a = adapter ?? gatedRoutes(routes);
  final c = await pumpAuthApp(tester, a);
  c.read(routerProvider).go('/reset?$query');
  await tester.pumpAndSettle();
  return a;
}

Future<void> _fill(
  WidgetTester tester, {
  String code = '483920',
  String password = 'newpass123',
  String? confirm,
}) async {
  await tester.enterText(codeField(), code);
  await typeInto(tester, 'New password', password);
  await typeInto(tester, 'Confirm new password', confirm ?? password);
}

Future<void> _submit(WidgetTester tester) async {
  // The action area scrolls with the form, so bring it into view first.
  await tester.ensureVisible(find.text('Reset password'));
  await tester.pump();
  await tester.tap(find.text('Reset password'));
  await pumpBriefly(tester);
}

SfCodeInput _code(WidgetTester tester) =>
    tester.widget<SfCodeInput>(find.byType(SfCodeInput));

void main() {
  testWidgets('renders with the email carried over and the neutral notice', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Choose a new password'), findsOneWidget);
    expect(
      tester.widget<TextField>(fieldFor('Email')).controller!.text,
      _email,
    );
    expect(find.byType(SfCodeInput), findsOneWidget);
    expect(fieldFor('New password'), findsOneWidget);
    expect(fieldFor('Confirm new password'), findsOneWidget);
    expect(
      tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
      'If an account exists, we sent a code to your email.',
    );
  });

  testWidgets('opened directly: empty email, no notice', (tester) async {
    await _open(tester, query: '');
    expect(tester.widget<TextField>(fieldFor('Email')).controller!.text, '');
    expect(find.byType(SfInlineBanner), findsNothing);
  });

  testWidgets('the email stays editable', (tester) async {
    await _open(tester);
    await typeInto(tester, 'Email', 'other@student.example.edu');
    expect(
      tester.widget<TextField>(fieldFor('Email')).controller!.text,
      'other@student.example.edu',
    );
  });

  group('validation on submit', () {
    final cases = <String, (Future<void> Function(WidgetTester), String)>{
      'code needed': ((t) => _fill(t, code: ''), 'Enter the 6-digit code.'),
      'code length': ((t) => _fill(t, code: '123'), 'The code has 6 digits.'),
      'password short': (
        (t) => _fill(t, password: 'ab1'),
        'Use at least 8 characters.',
      ),
      'password needs a number': (
        (t) => _fill(t, password: 'abcdefgh'),
        'Include at least one letter and one number.',
      ),
      'confirm must match': (
        (t) => _fill(t, confirm: 'different1'),
        'Passwords do not match.',
      ),
    };
    for (final e in cases.entries) {
      testWidgets(e.key, (tester) async {
        final adapter = await _open(tester);
        await e.value.$1(tester);
        await _submit(tester);
        expect(find.text(e.value.$2), findsOneWidget);
        expect(adapter.requests, isEmpty);
      });
    }

    testWidgets('invalid email', (tester) async {
      final adapter = await _open(tester, query: 'email=bad');
      await _fill(tester);
      await _submit(tester);
      expect(find.textContaining('Enter a valid email'), findsOneWidget);
      expect(hasFocus(tester, fieldFor('Email')), isTrue);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('focus goes to the first invalid field', (tester) async {
      await _open(tester);
      await _submit(tester);
      expect(find.text('Enter the 6-digit code.'), findsOneWidget);
      expect(hasFocus(tester, codeField()), isTrue);

      await tester.enterText(codeField(), '123456');
      await _submit(tester);
      expect(hasFocus(tester, fieldFor('New password')), isTrue);

      await typeInto(tester, 'New password', 'newpass123');
      await _submit(tester);
      expect(hasFocus(tester, fieldFor('Confirm new password')), isTrue);
    });
  });

  testWidgets('validation on blur, including the code', (tester) async {
    await _open(tester);
    await tester.tap(codeField());
    await tester.pump();
    await tester.enterText(codeField(), '12');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.text('The code has 6 digits.'), findsOneWidget);
    expect(_code(tester).errorText, isNotNull);

    await focusField(tester, 'New password');
    await typeInto(tester, 'New password', 'short');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
  });

  group('server errors', () {
    testWidgets('field errors land under their field', (tester) async {
      await _open(
        tester,
        routes: {
          resetRoute: (_) => jsonResponse(422, {
            'message': 'invalid',
            'errors': {
              'email': ['Email server error'],
              'code': ['Code server error'],
              'password': ['Password server error'],
              'password_confirmation': ['Confirm server error'],
            },
          }),
        },
      );
      await _fill(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      for (final m in [
        'Email server error',
        'Code server error',
        'Password server error',
        'Confirm server error',
      ]) {
        expect(find.text(m), findsOneWidget, reason: m);
      }
      expect(hasFocus(tester, fieldFor('Email')), isTrue);
      expect(_code(tester).errorText, 'Code server error');
    });

    // Contract: reset only ever returns invalid_code.
    for (final code in ['invalid_code']) {
      testWidgets('$code shows inline under the code', (tester) async {
        await _open(
          tester,
          routes: {
            resetRoute: (_) =>
                jsonResponse(422, {'message': 'x', 'code': code}),
          },
        );
        await _fill(tester);
        await _submit(tester);
        await tester.pumpAndSettle();
        expect(
          _code(tester).errorText,
          'That code is wrong or has expired. Request a new one.',
        );
        expect(hasFocus(tester, codeField()), isTrue);
        // The server message survives leaving the field.
        await focusField(tester, 'New password');
        expect(_code(tester).errorText, isNotNull);
        // Editing the code clears it.
        await tester.enterText(codeField(), '654321');
        await tester.pump();
        expect(_code(tester).errorText, isNull);
      });
    }

    testWidgets('throttled shows a banner', (tester) async {
      await _open(
        tester,
        routes: {
          resetRoute: (_) => jsonResponse(429, {
            'message': 'x',
            'code': 'throttled',
            'retry_after': 25,
          }),
        },
      );
      await _fill(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
      expect(banner.message, messageFor(const ApiThrottledException('x', 25)));
      expect(banner.variant, SfBannerVariant.error);
    });

    testWidgets('offline shows a banner', (tester) async {
      await _open(
        tester,
        adapter: GatedAdapter(
          (o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          ),
        ),
      );
      await _fill(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        messageFor(const ApiNetworkException()),
      );
    });
  });

  testWidgets('loading blocks a second submit', (tester) async {
    final adapter = await _open(
      tester,
      routes: {resetRoute: (_) => jsonResponse(204)},
    );
    await _fill(tester);
    adapter.hold();
    await _submit(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await _submit(tester);
    expect(adapter.count(resetRoute), 1);
    adapter.release();
    await tester.pumpAndSettle();
    expect(adapter.count(resetRoute), 1);
  });

  testWidgets('success goes to login with a confirmation', (tester) async {
    final adapter = gatedRoutes({resetRoute: (_) => jsonResponse(204)});
    final c = await pumpAuthApp(tester, adapter);
    c.read(routerProvider).go('/reset?email=$_email&sent=1');
    await tester.pumpAndSettle();
    await _fill(tester);
    await _submit(tester);
    await tester.pumpAndSettle();
    expect(adapter.lastBody(resetRoute), {
      'email': _email,
      'code': '483920',
      'password': 'newpass123',
      'password_confirmation': 'newpass123',
    });
    expect(c.read(sessionProvider), isA<SessionSignedOut>());
    expect(locationOf(c), Routes.login);
    final banner = tester.widget<SfInlineBanner>(find.byType(SfInlineBanner));
    expect(banner.message, 'Password updated. Log in.');
    expect(banner.variant, SfBannerVariant.success);
  });
}
