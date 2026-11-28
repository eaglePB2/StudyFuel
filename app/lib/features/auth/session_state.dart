import 'package:flutter/foundation.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// Who is using the app. [role] null means signed out.
@immutable
class SessionState {
  const SessionState({this.role});

  const SessionState.signedOut() : role = null;

  final UserRole? role;

  bool get isSignedIn => role != null;

  @override
  bool operator ==(Object other) => other is SessionState && other.role == role;

  @override
  int get hashCode => role.hashCode;
}
