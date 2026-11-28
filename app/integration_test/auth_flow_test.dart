import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Text, TextField;
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';
import 'package:studyfuel/main.dart' as app;

/// Mailpit (local mail catcher). 10.0.2.2 is the host from the emulator.
const _mailpitUrl = String.fromEnvironment(
  'MAILPIT_URL',
  defaultValue: 'http://10.0.2.2:8025',
);

const _password = 'Passw0rd!x';
const _newPassword = 'NewPassw0rd!y';

// ---- Mailpit ---------------------------------------------------------------

Future<Map<String, dynamic>> _getJson(String url) async {
  final client = HttpClient();
  try {
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw StateError('Mailpit $url -> ${res.statusCode}: $body');
    }
    return jsonDecode(body) as Map<String, dynamic>;
  } finally {
    client.close(force: true);
  }
}

/// Polls Mailpit for a message to [email] whose ID is not in [seen], and
/// returns its 6-digit code. Adds the message ID to [seen].
Future<String> _awaitCode(
  String email,
  Set<String> seen, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final deadline = DateTime.now().add(timeout);
  final query = Uri.encodeQueryComponent('to:"$email"');
  while (DateTime.now().isBefore(deadline)) {
    final list = await _getJson('$_mailpitUrl/api/v1/search?query=$query');
    final messages = (list['messages'] as List?) ?? const [];
    // Newest first.
    for (final m in messages) {
      final id = (m as Map<String, dynamic>)['ID'] as String;
      if (seen.contains(id)) continue;
      final detail = await _getJson('$_mailpitUrl/api/v1/message/$id');
      final text = (detail['Text'] as String?) ?? '';
      final match = RegExp(r'\b(\d{6})\b').firstMatch(text);
      if (match == null) continue;
      seen.add(id);
      return match.group(1)!;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  throw TimeoutException('No new Mailpit message with a code for $email');
}

// ---- UI helpers ------------------------------------------------------------

/// Pumps until [finder] matches (spinners never settle, so no pumpAndSettle).
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  final onScreen = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .join(' | ');
  throw TimeoutException(
    'Not found within $timeout: $finder\nOn screen: $onScreen',
  );
}

Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isEmpty) return;
  }
  throw TimeoutException('Still present after $timeout: $finder');
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SfTextField && w.label == label),
  matching: find.byType(TextField),
);

Finder _codeField() => find.descendant(
  of: find.byType(SfCodeInput),
  matching: find.byType(TextField),
);

Future<void> _type(WidgetTester tester, Finder finder, String text) async {
  // Routes underneath (e.g. Login under Forgot) keep their fields in the
  // tree; the topmost route's field is the last match.
  final field = finder.last;
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P2 auth flow against the real backend', (tester) async {
    // Start logged out regardless of what a previous run left on the device.
    await const SecureTokenStore().clear();

    final email =
        'it${DateTime.now().millisecondsSinceEpoch}@student.example.edu';
    final seenMail = <String>{};

    app.main();
    await pumpUntilFound(tester, find.text('Welcome back'));

    // Login -> Register.
    await _tap(tester, find.text('Create account'));
    await pumpUntilFound(tester, find.text('Create your account'));

    await _type(tester, _field('Full name'), 'Integration Tester');
    await _type(tester, _field('University email'), email);
    await _type(tester, _field('Phone number'), '012-345 6789');
    await _type(tester, _field('Password'), _password);
    await _type(tester, _field('Confirm password'), _password);
    await _tap(tester, find.text('Create account'));

    // Registered, unverified -> Verify screen.
    await pumpUntilFound(tester, find.text('Check your email'));

    final verifyCode = await _awaitCode(email, seenMail);
    await tester.enterText(_codeField(), verifyCode);
    await tester.pump();

    // Verified -> student shell.
    await pumpUntilFound(tester, find.byType(StudentShell));

    // Logout via Profile.
    await _tap(tester, find.text('Profile'));
    await pumpUntilFound(tester, find.text('Log out'));
    await _tap(tester, find.text('Log out'));
    await pumpUntilFound(tester, find.text('Welcome back'));

    // Forgot password.
    await _tap(tester, find.text('Forgot password?'));
    await pumpUntilFound(tester, find.text('Reset your password'));
    await _type(tester, _field('Email'), email);
    await _tap(tester, find.text('Send code'));
    await pumpUntilFound(tester, find.text('Choose a new password'));
    expect(
      find.text('If an account exists, we sent a code to your email.'),
      findsOneWidget,
    );

    final resetCode = await _awaitCode(email, seenMail);
    await tester.enterText(_codeField(), resetCode);
    await tester.pump();
    await _type(tester, _field('New password'), _newPassword);
    await _type(tester, _field('Confirm new password'), _newPassword);
    await _tap(tester, find.text('Reset password'));

    // Back at login with the success message.
    await pumpUntilFound(tester, find.text('Password updated. Log in.'));
    // Let the Forgot/Reset pages finish animating out so only Login's
    // fields remain in the tree.
    await pumpUntilGone(tester, find.text('Choose a new password'));
    expect(find.text('Welcome back'), findsOneWidget);

    // Old password no longer works.
    await _type(tester, _field('Email'), email);
    await _type(tester, _field('Password'), _password);
    await _tap(tester, find.text('Log in'));
    await pumpUntilFound(
      tester,
      find.text('Wrong email or password. Please try again.'),
    );

    // New password works.
    await _type(tester, _field('Password'), _newPassword);
    await _tap(tester, find.text('Log in'));
    await pumpUntilFound(tester, find.byType(StudentShell));
  });
}
