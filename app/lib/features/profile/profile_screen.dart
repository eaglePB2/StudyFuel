import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_button.dart';
import 'package:studyfuel/core/components/sf_button_variant.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/shared/feature_placeholder.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FeaturePlaceholder(
      title: 'Profile',
      message: 'Profile — coming in P6',
      extras: [
        SfButton(
          label: 'Log out',
          variant: SfButtonVariant.outlined,
          onPressed: () => ref.read(sessionProvider.notifier).logout(),
        ),
      ],
    );
  }
}
