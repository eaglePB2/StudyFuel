import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Placeholder session. Real login (P2) replaces [signInAs].
class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState.signedOut();

  void signInAs(UserRole role) => state = SessionState(role: role);

  void signOut() => state = const SessionState.signedOut();
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);
