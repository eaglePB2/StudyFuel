import 'package:flutter/widgets.dart' show Scrollable, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/router/routes.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';

/// Verify and Register under tight height: 2.0x text with the keyboard up, and
/// landscape with the keyboard up. The action area scrolls with the content,
/// so nothing overflows and every action can be scrolled into the visible
/// area above the keyboard.

const _keyboard = 280.0;

GatedAdapter _adapter() => gatedRoutes({
  meRoute: (_) => jsonResponse(200, {'user': userJson()}),
  logoutRoute: (_) => jsonResponse(204),
});

Future<void> _tighten(WidgetTester tester, {required bool landscape}) async {
  if (landscape) tester.view.physicalSize = const Size(800, 360);
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  addTearDown(tester.view.resetViewInsets);
  await tester.pump();
}

Future<void> _expectReachable(
  WidgetTester tester,
  List<Finder> actions,
) async {
  expect(tester.takeException(), isNull);
  final viewportBottom = tester.view.physicalSize.height - _keyboard;
  for (final action in actions) {
    await tester.scrollUntilVisible(
      action,
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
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
        ]);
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
        expect(find.text('University email'), findsWidgets);
        await _tighten(tester, landscape: landscape);
        await _expectReachable(tester, [
          find.text('Create account').last,
        ]);
      });
    });
  }
}
