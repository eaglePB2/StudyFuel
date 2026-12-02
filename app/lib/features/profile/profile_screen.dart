import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/profile/appearance_sheet.dart';
import 'package:studyfuel/features/profile/profile_header.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';
import 'package:studyfuel/features/profile/providers/theme_mode_notifier.dart';

/// Student Profile tab: who you are, then a settings list.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileStatsProvider);
          await ref.read(profileStatsProvider.future).then((_) {}, onError: (_) {});
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: SfSizes.maxContentWidth,
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const ProfileHeader(),
                SfListRow(
                  icon: Icons.person_outline,
                  label: 'Edit profile',
                  onTap: () => context.push(Routes.studentProfileEdit),
                ),
                SfListRow(
                  icon: Icons.lock_outline,
                  label: 'Change password',
                  onTap: () => context.push(Routes.studentProfilePassword),
                ),
                SfListRow(
                  icon: Icons.brightness_6_outlined,
                  label: 'Appearance',
                  value: themeModeLabel(ref.watch(themeModeProvider)),
                  onTap: () => showAppearanceSheet(context),
                ),
                SfListRow(
                  icon: Icons.help_outline,
                  label: 'FAQ',
                  onTap: () => context.push(Routes.studentProfileFaq),
                ),
                const Divider(height: 32),
                SfListRow(
                  icon: Icons.logout,
                  label: 'Log out',
                  destructive: true,
                  onTap: () => ref.read(sessionProvider.notifier).logout(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
