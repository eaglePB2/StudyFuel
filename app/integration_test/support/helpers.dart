import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show FocusManager;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Text, TextField;
import 'package:studyfuel/core/components/components.dart';

/// Mailpit (local mail catcher). 10.0.2.2 is the host from the emulator.
const mailpitUrl = String.fromEnvironment(
  'MAILPIT_URL',
  defaultValue: 'http://10.0.2.2:8025',
);

// ---- Mailpit ---------------------------------------------------------------

Future<Map<String, dynamic>> getJson(String url) async {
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
Future<String> awaitCode(
  String email,
  Set<String> seen, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final deadline = DateTime.now().add(timeout);
  final query = Uri.encodeQueryComponent('to:"$email"');
  while (DateTime.now().isBefore(deadline)) {
    final list = await getJson('$mailpitUrl/api/v1/search?query=$query');
    final messages = (list['messages'] as List?) ?? const [];
    // Newest first.
    for (final m in messages) {
      final id = (m as Map<String, dynamic>)['ID'] as String;
      if (seen.contains(id)) continue;
      final detail = await getJson('$mailpitUrl/api/v1/message/$id');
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
  throw TimeoutException(
    'Not found within $timeout: $finder\nOn screen: ${_onScreen()}',
  );
}

String _onScreen() => find
    .byType(Text)
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .whereType<String>()
    .join(' | ');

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

Finder sfField(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SfTextField && w.label == label),
  matching: find.byType(TextField),
);

Finder codeField() => find.descendant(
  of: find.byType(SfCodeInput),
  matching: find.byType(TextField),
);

/// Pumps until the topmost match of [finder] is hittable, i.e. no covering
/// route (mid-transition) or overlay absorbs a tap at its centre. Routes
/// underneath keep their widgets in the tree, so the topmost one is `.last`.
/// Returns that match; throws on timeout.
Future<Finder> pumpUntilHittable(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  await pumpUntilFound(tester, finder, timeout: timeout);
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    // Hit-testable matches only: the match list can change between two frames (list rebuild, route change).
    final hittable = finder.hitTestable();
    if (hittable.evaluate().isNotEmpty) return hittable.last;
    if (finder.evaluate().isNotEmpty) {
      // Every round: a page that lays out late (hours, reviews) moves the target after the first scroll.
      await tester.ensureVisible(finder.last);
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  throw TimeoutException(
    'Not hittable within $timeout: $finder\nOn screen: ${_onScreen()}',
  );
}

Future<void> typeInto(WidgetTester tester, Finder finder, String text) async {
  final field = await pumpUntilHittable(tester, finder);
  // Tap to focus and attach the text-input connection first: after tapOn
  // dismissed the keyboard, enterText alone silently drops the text.
  await tester.tap(field);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.enterText(field, text);
  await tester.pump();
}

/// Taps the topmost match of [finder] (routes underneath keep their widgets in
/// the tree, so `.first` can be an obscured copy). Closes the keyboard first,
/// since on the emulator the IME covers buttons near the bottom of the screen.
/// A tap that still misses throws instead of timing out on a later wait.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  FocusManager.instance.primaryFocus?.unfocus();
  final end = DateTime.now().add(const Duration(seconds: 5));
  do {
    await tester.pump(const Duration(milliseconds: 100));
  } while (tester.view.viewInsets.bottom > 0 && DateTime.now().isBefore(end));
  final target = await pumpUntilHittable(tester, finder);
  await tester.tap(target);
  await tester.pump();
}

/// Registers a fresh student through the UI and verifies via Mailpit.
/// Expects the app to be showing the login screen ("Welcome back").
Future<String> registerFreshStudent(
  WidgetTester tester, {
  String password = 'Passw0rd!x',
}) async {
  final email =
      'it${DateTime.now().millisecondsSinceEpoch}@student.example.edu';
  await tapOn(tester, find.text('Create account'));
  await pumpUntilFound(tester, find.text('Create your account'));
  await typeInto(tester, sfField('Full name'), 'Integration Tester');
  await typeInto(tester, sfField('University email'), email);
  await typeInto(tester, sfField('Phone number'), '012-345 6789');
  await typeInto(tester, sfField('Password'), password);
  await typeInto(tester, sfField('Confirm password'), password);
  await tapOn(tester, find.text('Create account'));
  await pumpUntilFound(tester, find.text('Check your email'));
  final code = await awaitCode(email, <String>{});
  await tester.enterText(codeField(), code);
  await tester.pump();
  return email;
}
