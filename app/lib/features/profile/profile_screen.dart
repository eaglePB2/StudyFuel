import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/dev/dev_switch_role_tile.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'Profile',
      message: 'Profile — coming in P6',
      extras: [DevSwitchRoleTile()],
    );
  }
}
