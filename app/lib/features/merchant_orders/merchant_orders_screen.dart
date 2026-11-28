import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/dev/dev_switch_role_tile.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

class MerchantOrdersScreen extends StatelessWidget {
  const MerchantOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'Orders',
      message: 'Order queue — coming soon',
      extras: [DevSwitchRoleTile()],
    );
  }
}
