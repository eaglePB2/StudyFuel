// Shared plumbing of the demo-footage drivers (docs/demo/footage.md).
//
// Recording protocol: the driver prints `@@REC start` / `@@REC stop` on stdout.
// tools/demo-footage/record.mjs starts `adb screenrecord` on the first and
// ends it on the second, so a take is: pre-roll (login, navigate: not
// recorded), marker, still head, the shot's actions, still tail, marker.
// Never `print` anything else starting with `@@REC`.

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart' show WidgetsApp;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';

import '../support/helpers.dart';

/// Password of every fictional demo account (DemoFootageSeeder).
const demoPassword = 'demo-footage-pass';
const studentEmail = 'student@footage.example';
const partnerEmail = 'partner@footage.example';

/// What `studyfuel:demo-footage <state>` printed, passed in by the runner.
const orderCode = String.fromEnvironment('ORDER_CODE');
const orderToken = String.fromEnvironment('ORDER_TOKEN');
const orderId = String.fromEnvironment('ORDER_ID');

/// Still frames before and after the actions, on top of the shot's length.
const headSeconds = 2.6; // screenrecord starts ~1 s after the marker; at least 1 s of still head must survive
const tailSeconds = 1.6;

/// Real-time wait that keeps frames flowing (animations, polls).
Future<void> hold(WidgetTester tester, double seconds) async {
  final end = DateTime.now().add(
    Duration(milliseconds: (seconds * 1000).round()),
  );
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

/// Runs [actions] between the recording markers, with the still head and tail.
Future<void> recorded(
  WidgetTester tester,
  Future<void> Function() actions,
) async {
  // ignore: avoid_print
  print('@@REC start');
  await hold(tester, headSeconds);
  await actions();
  await hold(tester, tailSeconds);
  // ignore: avoid_print
  print('@@REC stop');
  await hold(tester, 2.5); // the runner ends the recorder meanwhile; teardown must not reach the video
}

/// A finger drag of [total] over [seconds], in small steps, so the recording
/// shows a scroll and not a jump.
Future<void> slowDrag(
  WidgetTester tester,
  Finder where,
  Offset total, {
  double seconds = 1.0,
}) async {
  const steps = 25;
  final g = await tester.startGesture(
    tester.getCenter(where.first),
    kind: PointerDeviceKind.touch,
  );
  for (var i = 0; i < steps; i++) {
    await g.moveBy(total / steps.toDouble());
    await tester.pump(Duration(milliseconds: (seconds * 1000 / steps).round()));
  }
  await g.up();
  await tester.pump(const Duration(milliseconds: 200));
}

/// Clean app start (no stored session or cart), with optional overrides.
Future<SharedPreferences> bootApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  WidgetsApp.debugAllowBannerOverride = false; // no red DEBUG ribbon in the footage
  await const SecureTokenStore().clear();
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), ...overrides],
      child: const StudyfuelApp(),
    ),
  );
  await waitFor(tester, find.text('Welcome back'));
  return prefs;
}

/// Waits for [finder]. The dev API can be slow; a section that gave up shows "Try again", which is tapped like a person would.
Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 40}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  final retry = find.text('Try again');
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      return pumpUntilFound(tester, finder, timeout: const Duration(milliseconds: 100)); // throws with the screen text
    }
    if (retry.hitTestable().evaluate().isNotEmpty) await tester.tap(retry.hitTestable().first);
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> logIn(WidgetTester tester, String email) async {
  await typeInto(tester, sfField('Email'), email);
  await typeInto(tester, sfField('Password'), demoPassword);
  await tapOn(tester, find.text('Log in'));
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(StudyfuelApp)));
