import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Test user. Merchants and admins default to verified.
User testUser({
  UserRole role = UserRole.student,
  bool verified = true,
  int id = 1,
}) => User(
  id: id,
  name: 'Test ${role.name}',
  email: '${role.name}@student.example.edu',
  phone: '+60123456789',
  role: role,
  emailVerified: verified,
  createdAt: DateTime.utc(2026, 11, 28, 10),
);

/// Session fixed to [initial] from the start; no network. Logout just clears.
class FakeSessionNotifier extends SessionNotifier {
  FakeSessionNotifier(this.initial);

  final SessionState initial;

  @override
  SessionState build() => initial;

  @override
  Future<void> start() async {}

  @override
  Future<void> logout() async => state = const SessionSignedOut();
}

/// Override: signed in as [role] (verified by default).
Override signedInAs(UserRole role, {bool verified = true}) =>
    sessionProvider.overrideWith(
      () => FakeSessionNotifier(
        SessionSignedIn(testUser(role: role, verified: verified)),
      ),
    );

/// Override: any fixed session state.
Override sessionIs(SessionState state) =>
    sessionProvider.overrideWith(() => FakeSessionNotifier(state));

Override signedOut() => sessionIs(const SessionSignedOut());

Override sessionLoading() => sessionIs(const SessionLoading());

Override startupError() =>
    sessionIs(const SessionStartupError(ApiNetworkException()));
