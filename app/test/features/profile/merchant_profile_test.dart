import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/user_role.dart';

import '../../support/browse_harness.dart';
import '../../support/profile_harness.dart';

User _merchant() => User(
  id: 30,
  name: 'Kopi Corner',
  email: 'merchant@studyfuel.test',
  phone: null,
  role: UserRole.merchant,
  emailVerified: true,
  createdAt: DateTime.utc(2026, 11, 28, 10),
);

void main() {
  testWidgets('merchant: no stats line, no stats request, no FAQ', (t) async {
    final repo = FakeProfileRepo();
    await pumpProfile(t, repo, user: _merchant());
    expect(find.text('Kopi Corner'), findsOneWidget);
    expect(find.text('merchant@studyfuel.test'), findsOneWidget);
    expect(find.textContaining('collected'), findsNothing);
    expect(find.byType(SfSkeleton), findsNothing);
    expect(repo.calls, isNot(contains('stats')));
    expect(find.text('FAQ'), findsNothing);
  });

  testWidgets('merchant keeps edit, password, appearance and log out', (
    t,
  ) async {
    await pumpProfile(t, FakeProfileRepo(), user: _merchant());
    for (final label in [
      'Edit profile',
      'Change password',
      'Appearance',
      'Log out',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('merchant rows go to the /merchant pages', (t) async {
    final router = await pumpProfile(t, FakeProfileRepo(), user: _merchant());
    await tapAndWait(t, find.text('Edit profile'));
    expect(topPath(router), '/merchant/profile/edit');
    router.pop();
    await pumpTransition(t);

    await tapAndWait(t, find.text('Change password'));
    expect(topPath(router), '/merchant/profile/password');
  });

  testWidgets('pull to refresh does not ask for stats', (t) async {
    final repo = FakeProfileRepo();
    await pumpProfile(t, repo, user: _merchant());
    await t.fling(find.text('Kopi Corner'), const Offset(0, 400), 1000);
    await pumpTransition(t);
    expect(repo.calls, isNot(contains('stats')));
  });

  testWidgets('student is unchanged: stats, FAQ and student routes', (t) async {
    final repo = FakeProfileRepo();
    final router = await pumpProfile(t, repo);
    expect(
      find.text('7 orders collected · Member since Nov 2026'),
      findsOneWidget,
    );
    expect(repo.calls, contains('stats'));
    expect(find.text('FAQ'), findsOneWidget);
    await tapAndWait(t, find.text('Edit profile'));
    expect(topPath(router), '/student/profile/edit');
  });
}
