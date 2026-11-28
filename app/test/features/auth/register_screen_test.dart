import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show FocusManager;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, TextField, TextInputAction;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';
import 'package:studyfuel/features/auth/auth_validators.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

Future<GatedAdapter> _open(
  WidgetTester tester, {
  Map<String, ResponseBody Function(RequestOptions o)>? routes,
  GatedAdapter? adapter,
}) async {
  final a = adapter ?? gatedRoutes(routes ?? {});
  await pumpAuthApp(tester, a);
  await tester.tap(find.text('Create account'));
  await tester.pumpAndSettle();
  return a;
}

Future<void> _fill(
  WidgetTester tester, {
  String name = 'Aina Rahman',
  String email = 'aina@student.example.edu',
  String phone = '012-345 6789',
  String password = 'secret123',
  String? confirm,
}) async {
  await typeInto(tester, 'Full name', name);
  await typeInto(tester, 'University email', email);
  await typeInto(tester, 'Phone number', phone);
  await typeInto(tester, 'Password', password);
  await typeInto(tester, 'Confirm password', confirm ?? password);
}

Future<void> _submit(WidgetTester tester) async {
  final button = find.widgetWithText(SfButton, 'Create account');
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await pumpBriefly(tester);
}

void main() {
  group('rules (pure)', () {
    test('phone formats', () {
      for (final ok in [
        '0123456789',
        '012-345 6789',
        '01123456789',
        '60123456789',
        '+60123456789',
        '+6011-2345 6789',
      ]) {
        expect(AuthValidators.phone(ok), isNull, reason: ok);
      }
      for (final bad in ['', '123', '0223456789', '012345', '+6512345678']) {
        expect(AuthValidators.phone(bad), isNotNull, reason: bad);
      }
    });

    test('phone normalises to +601...', () {
      expect(AuthValidators.normalizePhone('012-345 6789'), '+60123456789');
      expect(AuthValidators.normalizePhone('60123456789'), '+60123456789');
      expect(AuthValidators.normalizePhone('+60123456789'), '+60123456789');
    });

    test('password needs 8+ characters, a letter and a number', () {
      expect(AuthValidators.newPassword('abc1'), isNotNull);
      expect(AuthValidators.newPassword('abcdefgh'), isNotNull);
      expect(AuthValidators.newPassword('12345678'), isNotNull);
      expect(AuthValidators.newPassword('abcdefg1'), isNull);
    });
  });

  testWidgets('renders every field, hints and helpers', (tester) async {
    await _open(tester);
    expect(find.text('Create your account'), findsOneWidget);
    for (final l in [
      'Full name',
      'University email',
      'Phone number',
      'Password',
      'Confirm password',
    ]) {
      expect(fieldFor(l), findsOneWidget, reason: l);
    }
    expect(find.text('you@your-university.edu'), findsOneWidget);
    expect(find.text('01X-XXX XXXX'), findsOneWidget);
    expect(find.text('8+ characters, a letter and a number'), findsOneWidget);
  });

  testWidgets('keyboard types and autofill hints', (tester) async {
    await _open(tester);
    TextField f(String l) => tester.widget<TextField>(fieldFor(l));
    expect(f('University email').keyboardType, TextInputType.emailAddress);
    expect(f('Phone number').keyboardType, TextInputType.phone);
    expect(f('Full name').textInputAction, TextInputAction.next);
    expect(f('Confirm password').textInputAction, TextInputAction.done);
    expect(f('Password').autofillHints, contains('newPassword'));
  });

  group('validation on submit', () {
    final cases = <String, (Future<void> Function(WidgetTester), String)>{
      'name required': ((t) => _fill(t, name: ''), 'Enter your name.'),
      'name too long': (
        (t) => _fill(t, name: 'x' * 101),
        'Name can be at most 100 characters.',
      ),
      'email format': (
        (t) => _fill(t, email: 'aina@'),
        'Enter a valid email, like you@school.edu.',
      ),
      'phone format': (
        (t) => _fill(t, phone: '123'),
        'Enter a Malaysian mobile number, like 012-345 6789.',
      ),
      'password too short': (
        (t) => _fill(t, password: 'abc1'),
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

    testWidgets('empty form: all errors, focus on the name', (tester) async {
      await _open(tester);
      await _submit(tester);
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Enter your phone number.'), findsOneWidget);
      expect(find.text('Enter a password.'), findsOneWidget);
      expect(find.text('Confirm your password.'), findsOneWidget);
      expect(hasFocus(tester, fieldFor('Full name')), isTrue);
    });

    testWidgets('focus goes to the first invalid field', (tester) async {
      await _open(tester);
      await _fill(tester, phone: 'abc');
      await _submit(tester);
      expect(hasFocus(tester, fieldFor('Phone number')), isTrue);
    });
  });

  testWidgets('validation on blur', (tester) async {
    await _open(tester);
    await focusField(tester, 'University email');
    await typeInto(tester, 'University email', 'nope');
    await focusField(tester, 'Phone number');
    expect(find.textContaining('Enter a valid email'), findsOneWidget);
    await typeInto(tester, 'Phone number', '12');
    await focusField(tester, 'Password');
    expect(find.textContaining('Malaysian mobile'), findsOneWidget);
    await typeInto(tester, 'Password', 'short');
    await focusField(tester, 'Confirm password');
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await typeInto(tester, 'Confirm password', 'other');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  group('server errors', () {
    testWidgets('each field error lands under its field', (tester) async {
      await _open(
        tester,
        routes: {
          registerRoute: (_) => jsonResponse(422, {
            'message': 'invalid',
            'errors': {
              'name': ['Name server error'],
              'email': ['Use a university email.'],
              'phone': ['Phone server error'],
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
        'Name server error',
        'Use a university email.',
        'Phone server error',
        'Password server error',
        'Confirm server error',
      ]) {
        expect(find.text(m), findsOneWidget, reason: m);
      }
      expect(find.byType(SfInlineBanner), findsNothing);
      expect(hasFocus(tester, fieldFor('Full name')), isTrue);
    });

    testWidgets('email error: focus on email, kept after blur', (tester) async {
      await _open(
        tester,
        routes: {
          registerRoute: (_) => jsonResponse(422, {
            'message': 'invalid',
            'errors': {
              'email': ['Use a university email.'],
            },
          }),
        },
      );
      await _fill(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(hasFocus(tester, fieldFor('University email')), isTrue);
      await focusField(tester, 'Phone number');
      expect(find.text('Use a university email.'), findsOneWidget);
      await typeInto(tester, 'University email', 'x@y.edu');
      expect(find.text('Use a university email.'), findsNothing);
    });

    testWidgets('throttled shows a banner', (tester) async {
      await _open(
        tester,
        routes: {
          registerRoute: (_) => jsonResponse(429, {
            'message': 'x',
            'code': 'throttled',
            'retry_after': 30,
          }),
        },
      );
      await _fill(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SfInlineBanner>(find.byType(SfInlineBanner)).message,
        messageFor(const ApiThrottledException('x', 30)),
      );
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
      routes: {registerRoute: (_) => jsonResponse(201, authBody())},
    );
    await _fill(tester);
    adapter.hold();
    await _submit(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await _submit(tester);
    expect(adapter.count(registerRoute), 1);
    adapter.release();
    await tester.pumpAndSettle();
    expect(adapter.count(registerRoute), 1);
  });

  testWidgets('success sends normalised data and lands on verify', (
    tester,
  ) async {
    final adapter = gatedRoutes({
      registerRoute: (_) => jsonResponse(201, authBody()),
    });
    final c = await pumpAuthApp(tester, adapter);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await _fill(tester, name: '  Aina Rahman ', phone: '012-345 6789');
    await _submit(tester);
    await tester.pumpAndSettle();
    expect(adapter.lastBody(registerRoute), {
      'name': 'Aina Rahman',
      'email': 'aina@student.example.edu',
      'phone': '+60123456789',
      'password': 'secret123',
      'password_confirmation': 'secret123',
      'device_name': 'Studyfuel app',
    });
    final session = c.read(sessionProvider);
    expect(session, isA<SessionSignedIn>());
    expect(session.user!.emailVerified, isFalse);
    expect(locationOf(c), Routes.verify);
  });
}
