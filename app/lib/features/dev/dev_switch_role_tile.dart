import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';

/// "Switch role (dev)" tile. Renders nothing unless the dev picker is on.
class DevSwitchRoleTile extends ConsumerWidget {
  const DevSwitchRoleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kEnableDevRolePicker) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.swap_horiz),
      title: const Text('Switch role (dev)'),
      onTap: () => ref.read(sessionProvider.notifier).signOut(),
    );
  }
}
