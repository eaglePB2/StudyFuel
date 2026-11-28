import 'package:material_ui/material_ui.dart';

/// One destination of [SfAppShell].
@immutable
class SfNavDestination {
  const SfNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Shown as a badge when greater than zero.
  final int? badgeCount;
}
