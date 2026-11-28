import 'package:flutter/foundation.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Who is using the app.
@immutable
sealed class SessionState {
  const SessionState();

  /// The signed-in user, or null.
  User? get user => null;

  UserRole? get role => user?.role;

  bool get isSignedIn => user != null;
}

/// Startup: the stored token is being checked.
final class SessionLoading extends SessionState {
  const SessionLoading();

  @override
  bool operator ==(Object other) => other is SessionLoading;

  @override
  int get hashCode => (SessionLoading).hashCode;
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();

  @override
  bool operator ==(Object other) => other is SessionSignedOut;

  @override
  int get hashCode => (SessionSignedOut).hashCode;
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.user);

  @override
  final User user;

  @override
  bool operator ==(Object other) =>
      other is SessionSignedIn && other.user == user;

  @override
  int get hashCode => user.hashCode;
}

/// Startup could not reach the server. The token is kept; the user can retry.
final class SessionStartupError extends SessionState {
  const SessionStartupError(this.error);

  final ApiException error;

  @override
  bool operator ==(Object other) =>
      other is SessionStartupError && other.error == error;

  @override
  int get hashCode => error.hashCode;
}
