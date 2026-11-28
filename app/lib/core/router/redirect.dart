import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/auth/user_role.dart';

bool _isUnder(String location, String prefix) =>
    location == prefix || location.startsWith('$prefix/');

/// Role gate. Returns the location to go to, or null to stay.
String? redirectFor({
  required UserRole? role,
  required String location,
  required bool devPickerEnabled,
}) {
  switch (role) {
    case null:
      final home = devPickerEnabled ? Routes.dev : Routes.login;
      return location == home ? null : home;
    case UserRole.student:
      return _isUnder(location, Routes.studentPrefix)
          ? null
          : Routes.studentMenu;
    case UserRole.merchant:
      return _isUnder(location, Routes.merchantPrefix)
          ? null
          : Routes.merchantOrders;
    case UserRole.admin:
      return location == Routes.admin ? null : Routes.admin;
  }
}
