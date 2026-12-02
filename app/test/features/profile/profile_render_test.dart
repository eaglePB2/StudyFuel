import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/profile/providers/theme_mode_notifier.dart';

import '../../support/profile_fixtures.dart';
import '../../support/profile_harness.dart';

/// 200% text in dark mode on a 360x800 phone: nothing may overflow.
void main() {
  for (final (name, path) in [
    ('profile', null),
    ('edit profile', Routes.studentProfileEdit),
    ('change password', Routes.studentProfilePassword),
  ]) {
    testWidgets('$name renders at 200% text in dark mode', (t) async {
      final router = await pumpProfile(
        t,
        FakeProfileRepo(),
        user: profileUser(avatar: avatarUrl),
        textScale: 2.0,
        prefs: {themeModeKey: 'dark'},
      );
      if (path != null) await openPage(t, router, path);
      expect(t.takeException(), isNull);
    });
  }
}
