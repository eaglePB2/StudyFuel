import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/redirect.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';
import 'package:studyfuel/features/profile/data/profile_repository.dart';

import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/cart_support.dart';
import '../../support/fakes.dart';
import '../../support/profile_fixtures.dart';
import '../../support/profile_harness.dart';
import '../../support/session_overrides.dart';

SessionState _in(User u) => SessionSignedIn(u);

void main() {
  group('redirectInputsChanged', () {
    final base = profileUser();

    test('same state is unchanged', () {
      expect(redirectInputsChanged(_in(base), _in(base)), isFalse);
    });

    test('name, phone and avatar edits are unchanged', () {
      for (final next in [
        profileUser(name: 'New Name'),
        profileUser(phone: null),
        profileUser(avatar: avatarUrl),
      ]) {
        expect(redirectInputsChanged(_in(base), _in(next)), isFalse);
      }
    });

    test('type change is changed', () {
      expect(
        redirectInputsChanged(const SessionLoading(), const SessionSignedOut()),
        isTrue,
      );
      expect(
        redirectInputsChanged(_in(base), const SessionSignedOut()),
        isTrue,
      );
      expect(
        redirectInputsChanged(const SessionSignedOut(), _in(base)),
        isTrue,
      );
    });

    test('role change is changed', () {
      expect(
        redirectInputsChanged(
          _in(testUser(role: UserRole.student)),
          _in(testUser(role: UserRole.merchant)),
        ),
        isTrue,
      );
    });

    test('email verification change is changed', () {
      expect(
        redirectInputsChanged(_in(testUser(verified: false)), _in(testUser())),
        isTrue,
      );
    });
  });

  group('real router keeps the stack on profile changes', () {
    Future<ProviderContainer> pump(WidgetTester t, FakeProfileRepo repo) async {
      t.view.physicalSize = tall;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final c = ProviderContainer(
        overrides: [
          await emptyPrefsOverride(),
          sessionIs(_in(profileUser())),
          profileRepositoryProvider.overrideWithValue(repo),
          dioProvider.overrideWithValue(browseDio(browseAdapter())),
          healthRepositoryProvider.overrideWithValue(
            const FakeHealthRepository(HealthStatus.ok),
          ),
        ],
      );
      addTearDown(c.dispose);
      await t.pumpWidget(
        UncontrolledProviderScope(container: c, child: const StudyfuelApp()),
      );
      await t.pumpAndSettle();
      c.read(routerProvider).go(Routes.studentProfile);
      await t.pumpAndSettle();
      unawaited(c.read(routerProvider).push<void>(Routes.studentProfileEdit));
      await t.pumpAndSettle();
      return c;
    }

    testWidgets('saving the name pops Edit profile back to Profile', (t) async {
      final repo = FakeProfileRepo();
      await pump(t, repo);
      expect(find.text('Save'), findsOneWidget);

      await typeIn(t, 'Name', 'Aina Binti');
      await tapAndWait(t, find.text('Save'));

      expect(repo.calls, contains(startsWith('update Aina Binti')));
      expect(find.text('Save'), findsNothing);
      expect(find.text('Aina Binti'), findsWidgets);
      expect(find.text('Edit profile'), findsOneWidget); // the profile button
      expect(find.text('Cart'), findsOneWidget); // bottom nav shell
    });

    testWidgets('a new avatar keeps Edit profile pushed', (t) async {
      final c = await pump(t, FakeProfileRepo());
      c
          .read(sessionProvider.notifier)
          .updateUser(profileUser(avatar: avatarUrl));
      await t.pumpAndSettle();

      expect(find.text('Save'), findsOneWidget);
    });
  });
}
