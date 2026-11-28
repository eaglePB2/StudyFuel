import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

/// Verify and Register under tight height: 2.0x text with the keyboard up, and
/// landscape with the keyboard up. The action area scrolls with the content,
/// so nothing overflows and every action can be scrolled into the visible
/// area above the keyboard.

// Portrait keyboard, and a compact one for 360dp-high landscape (a 280dp
// keyboard would leave ~80dp of body, less than one 48dp button; 240dp is
// the tallest where the scrolling scaffold fits and the old pinned one fails).
double _keyboard(bool landscape) => landscape ? 240.0 : 280.0;

GatedAdapter _adapter() => gatedRoutes({
  meRoute: (_) => jsonResponse(200, {'user': userJson()}),
  logoutRoute: (_) => jsonResponse(204),
});

Future<void> _tighten(WidgetTester tester, {required bool landscape}) async {
  if (landscape) tester.view.physicalSize = const Size(800, 360);
  tester.view.viewInsets = FakeViewPadding(bottom: _keyboard(landscape));
  addTearDown(tester.view.resetViewInsets);
  await tester.pump();
}

Future<void> _expectReachable(
  WidgetTester tester,
  List<Finder> actions, {
  required bool landscape,
}) async {
  expect(tester.takeException(), isNull);
  final viewportBottom = tester.view.physicalSize.height - _keyboard(landscape);
  for (final action in actions) {
    // SingleChildScrollView builds every child up front, so scrollUntilVisible
    // would be a no-op; ensureVisible really scrolls the target into view.
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    final rect = tester.getRect(action);
    expect(rect.top, greaterThanOrEqualTo(0), reason: '$action top');
    expect(rect.bottom, lessThanOrEqualTo(viewportBottom), reason: '$action');
    expect(tester.takeException(), isNull);
  }
}

void main() {
  for (final (name, scale, landscape) in [
    ('2.0x text with keyboard', 2.0, false),
    ('landscape with keyboard', 1.0, true),
  ]) {
    group(name, () {
      testWidgets('Verify: no overflow, every action reachable', (
        tester,
      ) async {
        final c = await pumpAuthApp(
          tester,
          _adapter(),
          token: 'tok',
          textScale: scale,
        );
        expect(locationOf(c), Routes.verify);
        await _tighten(tester, landscape: landscape);
        await _expectReachable(tester, [
          find.text('Verify'),
          find.textContaining('Resend'),
          find.text('Log out / use another account'),
        ], landscape: landscape);
      });

      testWidgets('Register: no overflow, every action reachable', (
        tester,
      ) async {
        await pumpAuthApp(tester, gatedRoutes({}), textScale: scale);
        // The link can sit below the fold at 2.0x text: scroll to it first so
        // the tap really lands, then prove we are on Register.
        await tester.ensureVisible(find.text('Create account'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        // Register-only widgets: proves the screen under test is Register.
        expect(find.text('Create your account'), findsOneWidget);
        expect(find.text('Forgot password?'), findsNothing);
        await _tighten(tester, landscape: landscape);
        await _expectReachable(tester, [
          find.widgetWithText(SfButton, 'Create account'),
          find.text('I already have an account'),
        ], landscape: landscape);
      });
    });
  }
}
