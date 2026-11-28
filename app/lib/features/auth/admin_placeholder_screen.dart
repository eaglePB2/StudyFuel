import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/dev/dev_switch_role_tile.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

/// Admins use the AdminFuel web dashboard, not this app.
class AdminPlaceholderScreen extends StatelessWidget {
  const AdminPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'Studyfuel',
      message: 'Admin uses the web dashboard',
      extras: [DevSwitchRoleTile()],
    );
  }
}
