import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/session_state.dart';
import 'package:studyfuel/features/auth/user_role.dart';

bool _isUnder(String location, String prefix) =>
    location == prefix || location.startsWith('$prefix/');

/// The student tab shell plus the browse and checkout pages pushed over it.
bool _isStudentArea(String location) =>
    _isUnder(location, Routes.studentPrefix) ||
    location == Routes.search ||
    _isUnder(location, Routes.checkoutPrefix) ||
    _isUnder(location, Routes.merchantsPrefix) ||
    _isUnder(location, Routes.foodsPrefix);

const _authRoutes = {
  Routes.login,
  Routes.register,
  Routes.forgot,
  Routes.reset,
};

/// Session and role gate. Returns the location to go to, or null to stay.
String? redirectFor({required SessionState session, required String location}) {
  switch (session) {
    case SessionLoading() || SessionStartupError():
      return location == Routes.splash ? null : Routes.splash;
    case SessionSignedOut():
      return _authRoutes.contains(location) ? null : Routes.login;
    case SessionSignedIn(:final user):
      if (user.needsEmailVerification) {
        return location == Routes.verify ? null : Routes.verify;
      }
      switch (user.role) {
        case UserRole.student:
          return _isStudentArea(location) ? null : Routes.studentMenu;
        case UserRole.merchant:
          return _isUnder(location, Routes.merchantPrefix)
              ? null
              : Routes.merchantOrders;
        case UserRole.admin:
          return location == Routes.admin ? null : Routes.admin;
      }
  }
}

/// Whether [redirectFor] could answer differently for [next] than for [prev].
/// Profile edits change the user but not these inputs.
bool redirectInputsChanged(SessionState prev, SessionState next) =>
    prev.runtimeType != next.runtimeType ||
    prev.role != next.role ||
    prev.user?.needsEmailVerification != next.user?.needsEmailVerification;
